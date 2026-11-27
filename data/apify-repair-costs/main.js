// RevvyAI repair-cost refresher — private Apify actor (weekly schedule).
// Scrapes public repair-cost estimator pages per repair type (+ optionally per
// state), normalizes to {repair_code, state, cost_low_usd, cost_high_usd},
// pushes the dataset AND upserts straight into Supabase when creds are given.
//
// Sources are config-driven: each catalog entry may carry one or more source
// URLs (RepairPal-style estimator pages). Parser is defensive: it looks for
// "$NNN - $NNN" / "$NNN to $NNN" ranges near the top of the page.

import { Actor } from 'apify';
import { gotScraping } from 'got-scraping';

await Actor.init();

const input = (await Actor.getInput()) || {};
const entries = input.entries || []; // [{repair_code, url, state?}]
const supabaseUrl = input.supabaseUrl || process.env.SUPABASE_URL;
const supabaseKey = input.supabaseServiceKey || process.env.SUPABASE_SERVICE_ROLE_KEY;

const proxyConfiguration = await Actor.createProxyConfiguration(
  input.proxy || { useApifyProxy: true },
);

const RANGE_RE = /\$\s?([\d,]{2,6})\s*(?:-|–|to)\s*\$\s?([\d,]{2,6})/i;

async function fetchRange(url) {
  const proxyUrl = await proxyConfiguration.newUrl();
  const res = await gotScraping({
    url, proxyUrl, timeout: { request: 45000 }, retry: { limit: 2 },
    throwHttpErrors: false, responseType: 'text',
  });
  if (res.statusCode >= 400) throw new Error(`HTTP ${res.statusCode}`);
  // strip tags, scan the first 20k chars (estimator headline sits near top)
  const text = res.body.replace(/<script[\s\S]*?<\/script>/gi, ' ')
    .replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').slice(0, 20000);
  const m = text.match(RANGE_RE);
  if (!m) throw new Error('no $low-$high range found');
  const low = parseInt(m[1].replace(/,/g, ''), 10);
  const high = parseInt(m[2].replace(/,/g, ''), 10);
  if (!(low > 0 && high >= low && high < 20000)) throw new Error(`implausible range ${low}-${high}`);
  return { low, high };
}

const rows = [];
for (const e of entries) {
  if (!e?.repair_code || !e?.url) continue;
  try {
    const { low, high } = await fetchRange(e.url);
    rows.push({
      repair_code: e.repair_code,
      state: (e.state || 'US').toUpperCase(),
      cost_low_usd: low,
      cost_high_usd: high,
      source: new URL(e.url).hostname.replace(/^www\./, ''),
      scraped_at: new Date().toISOString(),
      url: e.url,
    });
    console.log(`${e.repair_code} [${e.state || 'US'}]: $${low}-$${high}`);
  } catch (err) {
    console.log(`SKIP ${e.repair_code}: ${err.message}`);
  }
}

await Actor.pushData(rows);

// Upsert into Supabase (REST, no client lib needed)
if (supabaseUrl && supabaseKey && rows.length) {
  const payload = rows.map(({ repair_code, state, cost_low_usd, cost_high_usd, source }) => ({
    repair_code, state, cost_low_usd, cost_high_usd, source,
    updated_at: new Date().toISOString(),
  }));
  const res = await gotScraping({
    url: `${supabaseUrl}/rest/v1/repair_costs?on_conflict=repair_code,state`,
    method: 'POST',
    headers: {
      apikey: supabaseKey,
      authorization: `Bearer ${supabaseKey}`,
      'content-type': 'application/json',
      prefer: 'resolution=merge-duplicates',
    },
    body: JSON.stringify(payload),
    throwHttpErrors: false,
  });
  console.log(`Supabase upsert: HTTP ${res.statusCode} (${payload.length} rows)`);
}

console.log(`Done: ${rows.length}/${entries.length} entries refreshed.`);
await Actor.exit();
