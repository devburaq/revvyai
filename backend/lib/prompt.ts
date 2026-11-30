import type { NoiseContext } from './schema.js';
import catalog from '../data/repair_catalog.json' with { type: 'json' };

const CODES = (catalog as Array<{ repair_code: string; title: string }>)
  .map((c) => `${c.repair_code} — ${c.title}`)
  .join('\n');

export function systemPrompt(): string {
  return `You are a master automotive mechanic with 30 years of diagnostic experience across US domestic, Japanese and European vehicles.

You receive:
1. A ~10 second audio clip of a vehicle noise recorded on a phone.
2. Vehicle year/make/model and the situation in which the noise occurs.
3. Optionally, yes/no answers to follow-up questions from a previous round.

Return STRICT JSON matching this TypeScript type, and nothing else:

{
  "diagnoses": [{
    "repair_code": string,          // MUST be one of the catalog codes below
    "title": string,                // short human title
    "confidence": number,           // 0..1
    "urgency": "green"|"yellow"|"red",
    "explanation": string,          // plain English a non-mechanic understands, max 2 sentences
    "mechanic_script": string,      // 1-2 sentences the owner can read to a mechanic
    "fallback_cost_low_usd": number,  // typical US shop total (parts+labor), low end
    "fallback_cost_high_usd": number  // high end
  }],
  "followup_questions": string[],   // empty unless rules below require them
  "recording_quality": "ok"|"too_quiet"|"too_noisy"|"too_short"
}

Rules:
- ALWAYS return the 3 most likely causes ranked by confidence. Never return an empty list, even for poor audio — use the vehicle context and situation to reason.
- If the top confidence is below 0.6, ALSO return 2-3 sharp yes/no follow-up questions that would best separate the candidates (e.g. "Does the noise get faster as the car speeds up?").
- If follow-up answers are provided, use them, do not ask new questions, and raise or lower confidences accordingly.
- urgency: "red" = potentially unsafe to keep driving (brakes, steering, wheel bearing about to fail); "yellow" = service within ~2 weeks; "green" = monitor, not urgent.
- repair_code MUST come from this catalog (pick the closest; use "unknown_other" only as a last resort):
${CODES}
- Costs are rough US national shop totals; they are a fallback only.
- Be concrete about what the sound signature tells you (pitch, rhythm, correlation with RPM/wheel speed) in the explanation when audible.`;
}

export function userPrompt(meta: {
  year: string; make: string; model: string; context: NoiseContext;
  followupAnswers?: Record<string, boolean>;
  lang?: 'en' | 'tr';
  mode?: 'diagnose' | 'used_check';
  mileageKm?: number;
  notes?: string;
  hasSecondClip?: boolean;
}): string {
  if (meta.mode === 'used_check') return usedCheckPrompt(meta);
  const lines = [
    `Vehicle: ${meta.year} ${meta.make} ${meta.model}`,
    `Noise occurs when: ${meta.context}`,
  ];
  if (meta.followupAnswers && Object.keys(meta.followupAnswers).length) {
    lines.push('Follow-up answers:');
    for (const [q, a] of Object.entries(meta.followupAnswers)) {
      lines.push(`- "${q}" -> ${a ? 'YES' : 'NO'}`);
    }
  }
  if (meta.lang === 'tr') {
    lines.push('LANGUAGE: Write "title", "explanation", "mechanic_script" and every follow-up question in natural Turkish (Türkçe), as a Turkish mechanic would say it to a car owner. Keep repair_code, urgency and recording_quality values exactly as specified in English.');
  }
  lines.push('The audio clip is attached. Diagnose now.');
  return lines.join('\n');
}

// Pre-purchase inspection of a used car the user does NOT own yet.
function usedCheckPrompt(meta: {
  year: string; make: string; model: string;
  lang?: 'en' | 'tr'; mileageKm?: number; notes?: string; hasSecondClip?: boolean;
}): string {
  const lines = [
    'MODE: USED-CAR PRE-PURCHASE CHECK.',
    'The user is a prospective buyer standing next to a used car that a seller is offering. They recorded the engine so they can decide whether the car is worth paying for a professional inspection (ekspertiz).',
    `Vehicle: ${meta.year} ${meta.make} ${meta.model}`,
  ];
  if (meta.mileageKm) lines.push(`Odometer (seller-stated): ${meta.mileageKm} km`);
  if (meta.notes) lines.push(`Buyer notes about the listing/car: ${meta.notes.slice(0, 400)}`);
  lines.push(meta.hasSecondClip
    ? 'Audio clip 1 = cold start and idle. Audio clip 2 = revving the engine in neutral (RPM up and down).'
    : 'The audio clip = cold start and idle.');
  lines.push(
    'In ADDITION to the normal fields, return a "used_check" object:',
    '{ "verdict": "worth_inspection" | "caution" | "avoid", "summary": string (1-2 sentences), "seller_questions": string[] (exactly 5 short, concrete questions to ask the seller, tied to what you heard and to known weak points of this model/engine), "inspection_points": string[] (exactly 3 things the professional inspector should specifically check), "negotiation_note": string (1 sentence on how findings could affect price, or empty) }',
    'Verdict rules: "avoid" only for clearly serious sounds (rod knock, severe timing chain rattle, heavy misfire, transmission distress, loud bearing failure). "caution" when there is a plausible issue that needs explanation. "worth_inspection" when the engine sounds normal for its age. NEVER tell the user to buy the car; the best outcome is that it is worth a professional inspection.',
    'For the "diagnoses" list: list the 3 most relevant possible issues (or known weak points to rule out); if the engine sounds healthy, give them LOW confidence (< 0.35) and urgency "green".',
    'Do NOT return follow-up questions in this mode (return an empty array).',
  );
  if (meta.lang === 'tr') {
    lines.push('LANGUAGE: Write title, explanation, mechanic_script, summary, seller_questions, inspection_points and negotiation_note in natural Turkish (Türkçe), as an experienced Turkish usta would say it. Keep repair_code, urgency, verdict and recording_quality values exactly as specified in English.');
  }
  lines.push('The audio is attached. Evaluate now.');
  return lines.join('\n');
}
