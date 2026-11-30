// Provider-agnostic multimodal call. Default: Gemini Flash (native audio input,
// lowest cost). Swap providers by implementing callLlm with the same contract.

import { systemPrompt, userPrompt } from './prompt.js';
import type { LlmResult, NoiseContext } from './schema.js';

const GEMINI_MODEL = process.env.GEMINI_MODEL ?? 'gemini-flash-latest';
// Free-tier traffic from datacenter IPs gets queued on the flagship flash model;
// the lite model answers in <1s, so it is the resilience fallback.
const FALLBACK_MODEL = process.env.GEMINI_FALLBACK_MODEL ?? 'gemini-3.5-flash-lite';
const urlFor = (m: string) =>
  `https://generativelanguage.googleapis.com/v1beta/models/${m}:generateContent`;

export async function callLlm(args: {
  audioBase64: string;
  audioMime: string; // "audio/mp4" for m4a
  year: string; make: string; model: string;
  context: NoiseContext;
  followupAnswers?: Record<string, boolean>;
  lang?: 'en' | 'tr';
}): Promise<LlmResult> {
  const key = process.env.GEMINI_API_KEY;
  if (!key) throw new Error('GEMINI_API_KEY is not set');

  const body = {
    system_instruction: { parts: [{ text: systemPrompt() }] },
    contents: [{
      role: 'user',
      parts: [
        { text: userPrompt(args) },
        { inline_data: { mime_type: args.audioMime, data: args.audioBase64 } },
      ],
    }],
    generationConfig: {
      temperature: 0.2,
      response_mime_type: 'application/json',
    },
  };

  // Attempt 1: primary model (best audio quality). If it is queued/overloaded,
  // attempt 2 falls back to the lite model so the user still gets an answer.
  let res: globalThis.Response | undefined;
  let lastErr = '';
  for (let attempt = 0; attempt < 2; attempt++) {
    const model = attempt === 0 ? GEMINI_MODEL : FALLBACK_MODEL;
    try {
      res = await fetch(`${urlFor(model)}?key=${key}`, {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(attempt === 0 ? 18_000 : 25_000),
      });
      if (res.ok) break;
      lastErr = `LLM HTTP ${res.status}: ${(await res.text()).slice(0, 300)}`;
      if (res.status !== 503 && res.status !== 429) throw new Error(lastErr);
    } catch (e) {
      lastErr = (e as Error).message;
    }
    res = undefined;
  }
  if (!res) throw new Error(lastErr || 'LLM unreachable');
  const data = await res.json();
  const text: string | undefined = data?.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!text) throw new Error('LLM returned no content');

  const parsed = JSON.parse(text) as LlmResult;
  return sanitize(parsed);
}

// Never trust model output blindly; enforce the invariants the product promises.
function sanitize(r: LlmResult): LlmResult {
  const diagnoses = (r.diagnoses ?? [])
    .filter((d) => d && typeof d.repair_code === 'string')
    .slice(0, 3)
    .map((d) => ({
      repair_code: String(d.repair_code),
      title: String(d.title ?? d.repair_code).slice(0, 80),
      confidence: clamp(Number(d.confidence) || 0.3, 0.05, 0.99),
      urgency: (['green', 'yellow', 'red'] as const).includes(d.urgency) ? d.urgency : 'yellow',
      explanation: String(d.explanation ?? '').slice(0, 400),
      mechanic_script: String(d.mechanic_script ?? '').slice(0, 300),
      fallback_cost_low_usd: Math.max(0, Math.round(Number(d.fallback_cost_low_usd) || 0)),
      fallback_cost_high_usd: Math.max(0, Math.round(Number(d.fallback_cost_high_usd) || 0)),
    }))
    .sort((a, b) => b.confidence - a.confidence);

  if (diagnoses.length === 0) {
    // Product invariant: never empty. Generic but honest placeholder set.
    diagnoses.push({
      repair_code: 'unknown_other',
      title: 'Needs an in-person look',
      confidence: 0.3,
      urgency: 'yellow',
      explanation: 'The recording alone was not distinctive enough to isolate a single cause.',
      mechanic_script: 'Describe when the noise happens and ask for a quick road test.',
      fallback_cost_low_usd: 0,
      fallback_cost_high_usd: 0,
    });
  }

  const needFollowup = diagnoses[0].confidence < 0.6;
  return {
    diagnoses,
    followup_questions: needFollowup ? (r.followup_questions ?? []).slice(0, 3).map(String) : [],
    recording_quality: (['ok', 'too_quiet', 'too_noisy', 'too_short'] as const)
      .includes(r.recording_quality) ? r.recording_quality : 'ok',
  };
}

const clamp = (v: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, v));
