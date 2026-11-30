// Shared types for the diagnose pipeline. The iOS client mirrors these in Models.swift.

export type Urgency = 'green' | 'yellow' | 'red';
export type CostSource = 'db' | 'estimate';
export type RecordingQuality = 'ok' | 'too_quiet' | 'too_noisy' | 'too_short';
export type NoiseContext = 'idle' | 'accelerating' | 'braking' | 'turning' | 'driving' | 'startup';

export interface Diagnosis {
  repair_code: string;
  title: string;
  confidence: number;        // 0..1
  urgency: Urgency;
  explanation: string;       // plain English, <= 2 sentences
  cost_low_usd: number | null;
  cost_high_usd: number | null;
  cost_source: CostSource;
  mechanic_script: string;   // "tell your mechanic ..." text
  // Local-currency range (present when the request asked for a localized
  // market, e.g. lang=tr → TRY). Old clients ignore these fields.
  cost_low_local?: number;
  cost_high_local?: number;
  cost_currency?: 'TRY';
  cost_local_source?: CostSource;
}

export type UsedCheckVerdict = 'worth_inspection' | 'caution' | 'avoid';

/// Pre-purchase report for a used car the user is looking at (mode=used_check).
export interface UsedCheck {
  verdict: UsedCheckVerdict;         // never "buy" — best case is "worth an inspection"
  summary: string;                   // 1-2 sentences
  seller_questions: string[];        // up to 5
  inspection_points: string[];       // up to 3, what to ask the inspector to check
  negotiation_note: string;          // 1 sentence, may be empty
}

export interface DiagnoseResponse {
  used_check?: UsedCheck;            // present only for mode=used_check
  diagnoses: Diagnosis[];            // always 1..3, ranked by confidence
  followup_questions: string[];      // present when top confidence < 0.6
  recording_quality: RecordingQuality;
  session_id: string;                // echo for follow-up round & feedback
}

export interface DiagnoseRequestMeta {
  year: string;
  make: string;
  model: string;
  context: NoiseContext;
  state: string;                     // US state code, e.g. "NJ"
  device_id: string;
  session_id?: string;               // present on the follow-up round
  followup_answers?: Record<string, boolean>;
}

// What the LLM must return (before cost enrichment). Kept separate so the
// model never invents prices when we have real data.
export interface LlmDiagnosis {
  repair_code: string;
  title: string;
  confidence: number;
  urgency: Urgency;
  explanation: string;
  mechanic_script: string;
  fallback_cost_low_usd: number;     // used only when the DB has no row
  fallback_cost_high_usd: number;
}

export interface LlmResult {
  used_check?: UsedCheck;
  diagnoses: LlmDiagnosis[];
  followup_questions: string[];
  recording_quality: RecordingQuality;
}
