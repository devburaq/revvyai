// GET /api/privacy — RevvyAI privacy policy (required by App Review).
// Plain static HTML; also linked from the app's Settings and Paywall screens.

const PAGE = `<!doctype html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RevvyAI Privacy Policy</title>
<style>
  body { font-family: -apple-system, system-ui, sans-serif; max-width: 720px; margin: 0 auto; padding: 32px 20px; color: #1c1c1e; line-height: 1.6; }
  h1 { font-size: 28px; } h2 { font-size: 19px; margin-top: 28px; }
  p, li { font-size: 15px; } .muted { color: #6e6e73; font-size: 13px; }
  @media (prefers-color-scheme: dark) { body { background:#0e0f12; color:#f2f2f4; } .muted { color:#9a9ca3; } }
</style></head><body>
<h1>RevvyAI Privacy Policy</h1>
<p class="muted">Last updated: November 29, 2026</p>

<p>RevvyAI ("the app") helps you understand car noises by analyzing short audio recordings. We built it to collect as little data as possible. This policy explains what is processed and why.</p>

<h2>What we collect</h2>
<ul>
  <li><b>Audio recordings (10 seconds).</b> Recorded only when you tap Record. The clip is sent to our server and forwarded to an AI model (Google Gemini API) to produce a diagnosis. Clips are processed in memory and are <b>not stored</b> on our servers after the diagnosis is returned.</li>
  <li><b>Vehicle details you enter.</b> Year, make, model, and the noise context (e.g. "braking"), used only to improve the diagnosis.</li>
  <li><b>Approximate region (US state), if you choose one.</b> Used only to show regional repair-cost ranges. We never collect precise location.</li>
  <li><b>An anonymous device identifier.</b> A random ID generated on first launch, used for rate limiting and to link your optional feedback to a diagnosis session. It is not tied to your name, email, or any account.</li>
  <li><b>Diagnostic telemetry.</b> For each diagnosis we log the session ID, anonymous device ID, vehicle details, noise context, and the top result, so we can measure and improve accuracy.</li>
  <li><b>Optional feedback.</b> If you tap "Sounds right" / "Didn't match" (and optionally the actual repair and invoice amount), we store it to improve future results.</li>
</ul>

<h2>What we do NOT collect</h2>
<ul>
  <li>No account, name, email, or phone number — the app has no sign-up.</li>
  <li>No precise location, contacts, photos, or background microphone access. The microphone is used only while you record, and iOS shows the indicator.</li>
  <li>No advertising identifiers and no third-party advertising or analytics SDKs.</li>
</ul>

<h2>Payments</h2>
<p>Subscriptions and one-time purchases are processed by Apple through your App Store account. We use RevenueCat to validate purchases; RevenueCat receives an anonymous app user ID and purchase receipts, never your payment details. See <a href="https://www.revenuecat.com/privacy">RevenueCat's privacy policy</a>.</p>

<h2>Service providers</h2>
<ul>
  <li><b>Google Gemini API</b> — processes the audio clip and vehicle context to generate the diagnosis.</li>
  <li><b>Vercel</b> — hosts our API.</li>
  <li><b>Supabase</b> — stores repair-cost data, diagnostic telemetry, and feedback.</li>
  <li><b>RevenueCat</b> — purchase validation (only if you buy).</li>
</ul>

<h2>Retention & deletion</h2>
<p>Audio is not retained after processing. Telemetry and feedback are kept to improve the product and may be deleted on request. Since we hold no account data, send deletion requests with your approximate usage date to the address below and we will remove matching telemetry.</p>

<h2>Children</h2>
<p>RevvyAI is not directed at children under 13 and collects no personal information from any user.</p>

<h2>Changes</h2>
<p>We will update this page when the policy changes; material changes will be noted in the app's release notes.</p>

<h2>Contact</h2>
<p>Questions or requests: <a href="mailto:burakolgun242@gmail.com">burakolgun242@gmail.com</a>, or use the Support link on the app's App Store page.</p>
</body></html>`;

export function GET(): Response {
  return new Response(PAGE, {
    headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=3600' },
  });
}
