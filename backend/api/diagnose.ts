// POST /api/diagnose  — multipart/form-data
// fields: audio (file, m4a), year, make, model, context, state, device_id, lang (en|tr, optional)
// optional (follow-up round): session_id, followup_answers (JSON {question: bool})
//
// Node runtime (not edge): we need ~base64 of a 160KB file + 20s headroom.

import { callLlm } from '../lib/llm.js';
import { enrichCosts, logSession } from '../lib/costs.js';
import type { DiagnoseResponse, NoiseContext } from '../lib/schema.js';

const MAX_AUDIO_BYTES = 1_500_000; // ~1.5 MB hard cap
const CONTEXTS: NoiseContext[] = ['idle', 'accelerating', 'braking', 'turning', 'driving', 'startup'];

// Minimal in-memory rate limit per instance (best effort; real quota lives
// client-side behind RevenueCat + server logs for abuse review).
const hits = new Map<string, { n: number; t: number }>();
function rateLimited(deviceId: string): boolean {
  const now = Date.now();
  const h = hits.get(deviceId);
  if (!h || now - h.t > 60_000) { hits.set(deviceId, { n: 1, t: now }); return false; }
  h.n += 1;
  return h.n > 6; // 6 calls/min/device
}

// Vercel Node runtime: HTTP-method named exports use the Web handler signature.
export function GET(): Response {
  return json({ error: 'method_not_allowed' }, 405);
}

export async function POST(req: Request): Promise<Response> {
  let form: FormData;
  try {
    form = await req.formData();
  } catch {
    return json({ error: 'expected_multipart_form_data' }, 400);
  }

  const audio = form.get('audio');
  const year = str(form, 'year');
  const make = str(form, 'make');
  const model = str(form, 'model');
  const state = (str(form, 'state') || 'US').toUpperCase().slice(0, 2);
  const deviceId = str(form, 'device_id');
  const context = (str(form, 'context') || 'driving') as NoiseContext;
  const sessionId = str(form, 'session_id') || crypto.randomUUID();
  const lang: 'en' | 'tr' = str(form, 'lang') === 'tr' ? 'tr' : 'en';
  const mode: 'diagnose' | 'used_check' = str(form, 'mode') === 'used_check' ? 'used_check' : 'diagnose';
  const mileageKm = Math.max(0, Math.min(2_000_000, parseInt(str(form, 'mileage_km') || '0', 10) || 0)) || undefined;
  const notes = str(form, 'notes').slice(0, 400) || undefined;
  const audio2 = form.get('audio2');

  if (!(audio instanceof File)) return json({ error: 'audio_file_required' }, 400);
  if (!year || !make || !model) return json({ error: 'vehicle_fields_required' }, 400);
  if (!deviceId) return json({ error: 'device_id_required' }, 400);
  if (!CONTEXTS.includes(context)) return json({ error: 'invalid_context' }, 400);
  if (audio.size > MAX_AUDIO_BYTES) return json({ error: 'audio_too_large' }, 413);
  if (audio.size < 8_000) {
    const r: DiagnoseResponse = {
      diagnoses: [], followup_questions: [],
      recording_quality: 'too_short', session_id: sessionId,
    };
    return json(r, 200); // client shows "try again, hold closer" without charging a credit
  }
  if (rateLimited(deviceId)) return json({ error: 'rate_limited' }, 429);

  let followupAnswers: Record<string, boolean> | undefined;
  const fa = str(form, 'followup_answers');
  if (fa) { try { followupAnswers = JSON.parse(fa); } catch { /* ignore */ } }

  const buf = Buffer.from(await audio.arrayBuffer());
  const audioBase64 = buf.toString('base64');
  const audioMime = audio.type || 'audio/mp4';
  let audio2Base64: string | undefined, audio2Mime: string | undefined;
  if (mode === 'used_check' && audio2 instanceof File && audio2.size >= 8_000 && audio2.size <= MAX_AUDIO_BYTES) {
    audio2Base64 = Buffer.from(await audio2.arrayBuffer()).toString('base64');
    audio2Mime = audio2.type || 'audio/mp4';
  }

  try {
    const llm = await callLlm({ audioBase64, audioMime, year, make, model, context, followupAnswers, lang, mode, mileageKm, notes, audio2Base64, audio2Mime });
    const diagnoses = await enrichCosts(llm.diagnoses, state, lang);

    const resp: DiagnoseResponse = {
      ...(llm.used_check ? { used_check: llm.used_check } : {}),
      diagnoses,
      followup_questions: llm.followup_questions,
      recording_quality: llm.recording_quality,
      session_id: sessionId,
    };

    // fire-and-forget telemetry
    logSession({
      sessionId, deviceId, state, year, make, model, context,
      topCode: diagnoses[0]?.repair_code ?? 'none',
      topConfidence: diagnoses[0]?.confidence ?? 0,
    }).catch(() => {});

    return json(resp, 200);
  } catch (e) {
    console.error('diagnose_failed', (e as Error).message);
    return json({ error: 'diagnose_failed' }, 502);
  }
}

function str(form: FormData, key: string): string {
  const v = form.get(key);
  return typeof v === 'string' ? v.trim() : '';
}
function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  });
}
