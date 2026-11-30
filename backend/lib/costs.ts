// Cost enrichment: real numbers from Supabase when we have them, LLM fallback
// (clearly labeled "estimate") when we don't. The moat lives here.

import { createClient, SupabaseClient } from '@supabase/supabase-js';
import type { Diagnosis, LlmDiagnosis } from './schema.js';
import catalog from '../data/repair_catalog.json' with { type: 'json' };
import costsTr from '../data/repair_costs_tr.json' with { type: 'json' };

type TrRow = { low: number; high: number; basis: 'sourced' | 'estimate' };
const TR = (costsTr as { rows: Record<string, TrRow> }).rows;

type CatalogRow = {
  repair_code: string; title: string;
  national_low_usd: number; national_high_usd: number;
};
const CATALOG = new Map((catalog as CatalogRow[]).map((c) => [c.repair_code, c]));

let sb: SupabaseClient | null = null;
function supabase(): SupabaseClient | null {
  if (sb) return sb;
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) return null;
  sb = createClient(url, key, { auth: { persistSession: false } });
  return sb;
}

export async function enrichCosts(
  diags: LlmDiagnosis[],
  state: string,
  lang: 'en' | 'tr' = 'en',
): Promise<Diagnosis[]> {
  const out = await enrichUsd(diags, state);
  if (lang !== 'tr') return out;
  return out.map((d) => {
    const r = TR[d.repair_code];
    if (!r) return d;
    return {
      ...d,
      cost_low_local: r.low,
      cost_high_local: r.high,
      cost_currency: 'TRY' as const,
      cost_local_source: r.basis === 'sourced' ? 'db' as const : 'estimate' as const,
    };
  });
}

async function enrichUsd(
  diags: LlmDiagnosis[],
  state: string,
): Promise<Diagnosis[]> {
  const codes = diags.map((d) => d.repair_code);
  const db = supabase();
  const byCode = new Map<string, { low: number; high: number }>();

  if (db && codes.length) {
    // Prefer state rows; fall back to national rows (state = 'US').
    const { data } = await db
      .from('repair_costs')
      .select('repair_code,state,cost_low_usd,cost_high_usd')
      .in('repair_code', codes)
      .in('state', [state.toUpperCase(), 'US']);
    for (const row of data ?? []) {
      const existing = byCode.get(row.repair_code);
      const isState = row.state !== 'US';
      if (!existing || isState) {
        byCode.set(row.repair_code, { low: row.cost_low_usd, high: row.cost_high_usd });
      }
    }
  }

  return diags.map((d) => {
    const db_ = byCode.get(d.repair_code);
    const cat = CATALOG.get(d.repair_code);
    if (db_) {
      return toDiagnosis(d, db_.low, db_.high, 'db');
    }
    if (cat) {
      // Seed catalog = curated approximate nationals; still "db" tier for UX,
      // but you may choose to label it "estimate" until the scraper refreshes it.
      return toDiagnosis(d, cat.national_low_usd, cat.national_high_usd, 'db');
    }
    const low = d.fallback_cost_low_usd || null;
    const high = d.fallback_cost_high_usd || null;
    return toDiagnosis(d, low, high, 'estimate');
  });
}

function toDiagnosis(
  d: LlmDiagnosis,
  low: number | null,
  high: number | null,
  source: 'db' | 'estimate',
): Diagnosis {
  return {
    repair_code: d.repair_code,
    title: d.title,
    confidence: d.confidence,
    urgency: d.urgency,
    explanation: d.explanation,
    mechanic_script: d.mechanic_script,
    cost_low_usd: low,
    cost_high_usd: high,
    cost_source: source,
  };
}

export async function logSession(args: {
  sessionId: string; deviceId: string; state: string;
  year: string; make: string; model: string; context: string;
  topCode: string; topConfidence: number;
}): Promise<void> {
  const db = supabase();
  if (!db) return;
  await db.from('diagnose_sessions').insert({
    id: args.sessionId,
    device_id: args.deviceId,
    state: args.state.toUpperCase(),
    vehicle_year: args.year,
    vehicle_make: args.make,
    vehicle_model: args.model,
    noise_context: args.context,
    top_repair_code: args.topCode,
    top_confidence: args.topConfidence,
  }).throwOnError();
}
