-- RevvyAI — Supabase schema. Run once in the SQL editor.

create table if not exists repair_costs (
  repair_code   text not null,
  state         text not null default 'US',   -- 'US' = national, else 2-letter state
  cost_low_usd  integer not null,
  cost_high_usd integer not null,
  source        text not null default 'seed', -- seed | repairpal | yourmechanic | user_invoices
  updated_at    timestamptz not null default now(),
  primary key (repair_code, state)
);

create table if not exists diagnose_sessions (
  id              uuid primary key,
  device_id       text not null,
  state           text,
  vehicle_year    text,
  vehicle_make    text,
  vehicle_model   text,
  noise_context   text,
  top_repair_code text,
  top_confidence  real,
  created_at      timestamptz not null default now()
);
create index if not exists idx_sessions_device on diagnose_sessions(device_id);
create index if not exists idx_sessions_created on diagnose_sessions(created_at);

create table if not exists feedback (
  id                 bigint generated always as identity primary key,
  session_id         uuid not null,
  device_id          text not null,
  matched            boolean not null,
  actual_repair_code text,
  invoice_total_usd  integer,
  state              text,
  created_at         timestamptz not null default now()
);
create index if not exists idx_feedback_session on feedback(session_id);

-- Accuracy metric used in marketing ("verified by users"):
-- select round(100.0 * avg(case when matched then 1 else 0 end), 1) as match_rate
-- from feedback where created_at > now() - interval '90 days';

-- Service role key is used by the backend only; keep RLS on for anon.
alter table repair_costs enable row level security;
alter table diagnose_sessions enable row level security;
alter table feedback enable row level security;
