// GET /api/ping?m=<model> — measures Gemini latency from this deployment.
// Temporary diagnostics endpoint; safe to delete before launch.

export async function GET(req: Request): Promise<Response> {
  const key = process.env.GEMINI_API_KEY;
  if (!key) return j({ error: 'GEMINI_API_KEY not set' }, 500);
  const model = new URL(req.url).searchParams.get('m') ?? 'gemini-flash-latest';
  const t0 = Date.now();
  try {
    const r = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${key}`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        contents: [{ role: 'user', parts: [{ text: 'Reply with JSON {"ok":true}' }] }],
        generationConfig: { response_mime_type: 'application/json' },
      }),
      signal: AbortSignal.timeout(25_000),
    });
    const txt = (await r.text()).slice(0, 200);
    return j({ model, status: r.status, ms: Date.now() - t0, txt }, 200);
  } catch (e) {
    return j({ model, error: (e as Error).message, ms: Date.now() - t0 }, 502);
  }
}

function j(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  });
}
