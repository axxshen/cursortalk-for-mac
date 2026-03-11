create table if not exists public.trials (
  hardware_id text primary key,
  installation_id text,
  device_name text,
  trial_started_at timestamptz not null default timezone('utc', now()),
  trial_expires_at timestamptz not null,
  last_seen_at timestamptz not null default timezone('utc', now())
);
