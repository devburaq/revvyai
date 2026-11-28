// GET /api/demo — in-browser demo of the RevvyAI flow (mic → diagnose → result).
// Same origin as the API, so no CORS needed. Not linked anywhere; for testing.

const PAGE = `<!doctype html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RevvyAI Demo</title>
<style>
  :root { --bg:#0e0f12; --card:#1a1c21; --orange:#ff8a1e; --txt:#f2f2f4; --mut:#9a9ca3; }
  * { box-sizing:border-box; margin:0; font-family:-apple-system,system-ui,sans-serif; }
  body { background:#000; color:var(--txt); display:flex; justify-content:center; padding:24px 8px; }
  .phone { width:390px; min-height:760px; background:var(--bg); border-radius:44px; border:6px solid #26272c; padding:28px 20px 24px; position:relative; }
  h1 { font-size:22px; } .sub { color:var(--mut); font-size:13px; margin-top:4px; }
  .row { display:flex; gap:8px; margin-top:14px; }
  select { flex:1; background:var(--card); color:var(--txt); border:1px solid #2c2e34; border-radius:10px; padding:10px; font-size:14px; }
  .ctx { display:flex; flex-wrap:wrap; gap:8px; margin-top:12px; }
  .ctx button { background:var(--card); color:var(--mut); border:1px solid #2c2e34; border-radius:999px; padding:8px 12px; font-size:13px; }
  .ctx button.on { background:var(--orange); color:#000; border-color:var(--orange); font-weight:600; }
  .recwrap { display:flex; flex-direction:column; align-items:center; margin:30px 0 10px; }
  #rec { width:130px; height:130px; border-radius:50%; border:none; background:var(--orange); color:#000; font-size:16px; font-weight:700; cursor:pointer; }
  #rec.rec { background:#e03131; color:#fff; animation:pulse 1s infinite; }
  @keyframes pulse { 50% { transform:scale(1.05); } }
  #status { margin-top:14px; color:var(--mut); font-size:14px; min-height:20px; text-align:center; }
  .card { background:var(--card); border-radius:16px; padding:14px; margin-top:12px; }
  .card h3 { font-size:15px; display:flex; align-items:center; gap:8px; }
  .dot { width:10px; height:10px; border-radius:50%; display:inline-block; }
  .cost { color:var(--orange); font-weight:700; font-size:15px; margin-top:6px; }
  .exp { color:var(--mut); font-size:13px; margin-top:6px; line-height:1.4; }
  .script { background:#101114; border-left:3px solid var(--orange); padding:8px 10px; margin-top:8px; font-size:12.5px; color:#cfd1d6; }
  .badge { font-size:10px; padding:2px 6px; border-radius:6px; background:#2c2e34; color:var(--mut); margin-left:auto; }
  .fb { display:flex; gap:10px; margin-top:14px; }
  .fb button { flex:1; background:var(--card); border:1px solid #2c2e34; color:var(--txt); border-radius:10px; padding:10px; font-size:13px; cursor:pointer; }
  .note { color:var(--mut); font-size:11px; margin-top:16px; text-align:center; }
</style></head><body>
<div class="phone">
  <h1>RevvyAI <span style="color:var(--orange)">Demo</span></h1>
  <div class="sub">Shazam for car problems - web preview of the iOS app</div>
  <div class="row">
    <select id="year"></select>
    <select id="make"><option>Toyota</option><option>Honda</option><option>Ford</option><option>Chevrolet</option><option>BMW</option><option>Mercedes-Benz</option><option>Volkswagen</option><option>Hyundai</option><option>Kia</option><option>Nissan</option></select>
    <select id="model"><option>Camry</option><option>Corolla</option><option>Civic</option><option>Accord</option><option>F-150</option><option>Silverado</option><option>3 Series</option><option>C-Class</option><option>Golf</option><option>Elantra</option><option>Sportage</option><option>Altima</option><option>Other</option></select>
  </div>
  <div class="ctx" id="ctx"></div>
  <div class="recwrap">
    <button id="rec">TAP TO<br>RECORD</button>
    <div id="status">Records 10 seconds of your car's sound</div>
  </div>
  <div id="results"></div>
  <div class="note">Demo page - the real product is the iOS app. State: NJ fallback US.</div>
</div>
<script>
var CTX = ["idle","accelerating","braking","turning","driving","startup"];
var ctxSel = "driving";
var ctxDiv = document.getElementById("ctx");
CTX.forEach(function(c){
  var b = document.createElement("button"); b.textContent = c;
  if (c === ctxSel) b.className = "on";
  b.onclick = function(){ ctxSel = c; [].forEach.call(ctxDiv.children, function(x){ x.className = ""; }); b.className = "on"; };
  ctxDiv.appendChild(b);
});
var ySel = document.getElementById("year");
for (var y = 2026; y >= 1998; y--) { var o = document.createElement("option"); o.textContent = y; ySel.appendChild(o); }
ySel.value = "2018";

var deviceId = localStorage.getItem("revvy_demo_id") || (crypto.randomUUID ? crypto.randomUUID() : String(Math.random()));
localStorage.setItem("revvy_demo_id", deviceId);
var recBtn = document.getElementById("rec");
var statusEl = document.getElementById("status");
var resultsEl = document.getElementById("results");
var lastSession = null;
var recording = false;

recBtn.onclick = function(){ if (!recording) start(); };

function pickMime(){
  var cands = ["audio/mp4", "audio/webm;codecs=opus", "audio/webm"];
  for (var i = 0; i < cands.length; i++) if (window.MediaRecorder && MediaRecorder.isTypeSupported(cands[i])) return cands[i];
  return "";
}

function start(){
  navigator.mediaDevices.getUserMedia({ audio:true }).then(function(stream){
    recording = true;
    resultsEl.innerHTML = "";
    recBtn.className = "rec";
    var mime = pickMime();
    var mr = new MediaRecorder(stream, mime ? { mimeType: mime } : undefined);
    var chunks = [];
    mr.ondataavailable = function(e){ chunks.push(e.data); };
    mr.onstop = function(){
      stream.getTracks().forEach(function(t){ t.stop(); });
      recBtn.className = ""; recBtn.innerHTML = "TAP TO<br>RECORD"; recording = false;
      var blob = new Blob(chunks, { type: mr.mimeType || "audio/webm" });
      send(blob, mr.mimeType || "audio/webm");
    };
    var left = 10;
    recBtn.innerHTML = left + "s";
    statusEl.textContent = "Listening... hold your phone near the noise";
    var iv = setInterval(function(){
      left--; recBtn.innerHTML = left + "s";
      if (left <= 0) { clearInterval(iv); mr.stop(); }
    }, 1000);
    mr.start();
  }).catch(function(){ statusEl.textContent = "Microphone permission is required."; });
}

function send(blob, mime){
  statusEl.textContent = "Analyzing with AI... (5-20 s)";
  var ext = mime.indexOf("mp4") >= 0 ? "m4a" : "webm";
  var fd = new FormData();
  fd.append("audio", blob, "clip." + ext);
  fd.append("year", ySel.value);
  fd.append("make", document.getElementById("make").value);
  fd.append("model", document.getElementById("model").value);
  fd.append("context", ctxSel);
  fd.append("state", "NJ");
  fd.append("device_id", deviceId);
  fetch("/api/diagnose", { method:"POST", body: fd })
    .then(function(r){ return r.json().then(function(j){ return { ok: r.ok, j: j }; }); })
    .then(function(res){
      if (!res.ok) { statusEl.textContent = "Error: " + (res.j.error || "unknown") + " - try again"; return; }
      render(res.j);
    })
    .catch(function(){ statusEl.textContent = "Network error - try again"; });
}

function render(d){
  lastSession = d.session_id;
  if (d.recording_quality === "too_short") { statusEl.textContent = "Too short / too quiet - hold closer and try again (no credit used)"; return; }
  statusEl.textContent = "Top causes for this sound:";
  var colors = { green:"#2fb344", yellow:"#f5c518", red:"#e03131" };
  var html = "";
  (d.diagnoses || []).forEach(function(x, i){
    html += '<div class="card"><h3><span class="dot" style="background:' + (colors[x.urgency] || "#f5c518") + '"></span>'
      + (i+1) + ". " + esc(x.title)
      + '<span class="badge">' + Math.round((x.confidence||0)*100) + "%" + (x.cost_source === "db" ? " - real data" : " - estimate") + "</span></h3>"
      + '<div class="cost">$' + (x.cost_low_usd||0) + " - $" + (x.cost_high_usd||0) + " (NJ)</div>"
      + '<div class="exp">' + esc(x.explanation||"") + "</div>"
      + (x.mechanic_script ? '<div class="script">Tell your mechanic: "' + esc(x.mechanic_script) + '"</div>' : "")
      + "</div>";
  });
  if (d.followup_questions && d.followup_questions.length) {
    html += '<div class="card"><h3>To narrow it down:</h3><div class="exp">' + d.followup_questions.map(esc).join("<br>") + "</div></div>";
  }
  html += '<div class="fb"><button onclick="fb(true)">Sounds right</button><button onclick="fb(false)">Did not match</button></div>';
  resultsEl.innerHTML = html;
}

window.fb = function(matched){
  fetch("/api/feedback", { method:"POST", headers:{ "content-type":"application/json" },
    body: JSON.stringify({ session_id: lastSession, device_id: deviceId, matched: matched }) });
  statusEl.textContent = matched ? "Thanks! Logged." : "Logged - in the app this refunds your credit.";
};

function esc(s){ var d = document.createElement("div"); d.textContent = s; return d.innerHTML; }
</script>
</body></html>`;

export function GET(): Response {
  return new Response(PAGE, {
    headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-store' },
  });
}
