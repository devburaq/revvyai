// POST /api/feedback — JSON
// { session_id, device_id, matched: boolean, actual_repair_code?, invoice_total_usd?, state? }
// Feeds the accuracy loop + real-world cost table (the second moat).

import { createClient } from '@supabase/supabase-js';

// Vercel Node runtime: HTTP-method named exports use the Web handler signature.
export function GET(): Response {
  return json({ error: 'method_not_allowed' }, 405);
}

export async function POST(req: Request): Promise<Response> {
  let body: any;
  try { body = await req.json(); } catch { return json({ error: 'invalid_json' }, 400); }

  const { session_id, device_id, matched } = body ?? {};
  if (!session_id || !device_id || typeof matched !== 'boolean') {
    return json({ error: 'session_id_device_id_matched_required' }, 400);
  }

  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (url && key) {
    const sb = createClient(url, key, { auth: { persistSession: false } });
    await sb.from('feedback').insert({
      session_id,
      device_id,
      matched,
      actual_repair_code: body.actual_repair_code ?? null,
      invoice_total_usd: body.invoice_total_usd ?? null,
      state: (body.state ?? '').toUpperCase().slice(0, 2) || null,
    });
  }
  return json({ ok: true }, 200);
}

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status, headers: { 'content-type': 'application/json' },
  });
}
