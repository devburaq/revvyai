// GET /api/support — RevvyAI support page (App Store "Support URL").

const PAGE = `<!doctype html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RevvyAI Support</title>
<style>
  body { font-family: -apple-system, system-ui, sans-serif; max-width: 680px; margin: 0 auto; padding: 32px 20px; color: #1c1c1e; line-height: 1.6; }
  h1 { font-size: 28px; } h2 { font-size: 19px; margin-top: 28px; }
  p, li { font-size: 15px; } .muted { color: #6e6e73; font-size: 13px; }
  a { color: #ff8a1e; }
  @media (prefers-color-scheme: dark) { body { background:#0e0f12; color:#f2f2f4; } .muted { color:#9a9ca3; } }
</style></head><body>
<h1>RevvyAI Support</h1>
<p>RevvyAI listens to your car's noise for 10 seconds and tells you the likely cause, how urgent it is, and what the repair should cost.</p>

<h2>Frequently asked</h2>
<ul>
  <li><b>The diagnosis seems off.</b> Record closer to the noise source, with the engine state the noise happens in (idle, revving, driving). Answer the follow-up questions — they refine the result at no extra credit.</li>
  <li><b>Was I charged for a failed diagnosis?</b> No. A credit is only used when a result is delivered. "Didn't match" refunds your credit.</li>
  <li><b>How do I cancel my subscription?</b> iPhone Settings &rarr; your name &rarr; Subscriptions &rarr; RevvyAI Pro &rarr; Cancel. Apple handles all billing.</li>
  <li><b>How do I restore purchases?</b> RevvyAI &rarr; Settings &rarr; Restore purchases.</li>
  <li><b>Do you store my recordings?</b> No — clips are processed in memory and discarded. See the <a href="/api/privacy">privacy policy</a>.</li>
</ul>

<h2>Try the engine in your browser</h2>
<p>The same diagnosis backend runs at <a href="/api/demo">revvyai-mbo10.vercel.app/api/demo</a>.</p>

<h2>Contact</h2>
<p>Email: <a href="mailto:burakolgun242@gmail.com">burakolgun242@gmail.com</a> — we reply within 2 business days.</p>
<p class="muted">RevvyAI provides informational estimates, not professional mechanical advice.</p>
</body></html>`;

export function GET(): Response {
  return new Response(PAGE, {
    headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=3600' },
  });
}
