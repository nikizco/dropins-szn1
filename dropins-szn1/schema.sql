-- ══════════════════════════════════════════
-- DROP-INS SZN1 — Supabase Schema
-- Run this in your Supabase SQL Editor
-- ══════════════════════════════════════════

-- 1. MATCHES
create table if not exists matches (
  id text primary key,
  home_id text not null,
  away_id text not null,
  match_num integer not null,
  home_score integer default null,
  away_score integer default null,
  status text default 'pending' check (status in ('pending','live','done')),
  scheduled_time text default '',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 2. EVENTS (goals, cards, fouls etc)
create table if not exists events (
  id bigint generated always as identity primary key,
  match_id text references matches(id) on delete cascade,
  team_id text not null,
  player text default '',
  type text not null,
  minute integer default null,
  description text default '',
  created_at timestamptz default now()
);

-- 3. BONUS POINTS
create table if not exists bonus_points (
  id bigint generated always as identity primary key,
  team_id text not null,
  category text not null,
  points integer default 0,
  unique(team_id, category)
);

-- 4. PLAYER CARDS (for squad display)
create table if not exists player_cards (
  id bigint generated always as identity primary key,
  team_id text not null,
  player_name text not null,
  card_type text not null check (card_type in ('yellow','red')),
  match_id text references matches(id),
  created_at timestamptz default now()
);

-- ── SEED INITIAL DATA ──

-- Matches (3 round-robin fixtures)
insert into matches (id, home_id, away_id, match_num) values
  ('BLK-RED', 'black', 'red',   1),
  ('BLK-WHT', 'black', 'white', 2),
  ('RED-WHT', 'red',   'white', 3)
on conflict (id) do nothing;

-- Bonus points baseline (0 for all)
insert into bonus_points (team_id, category, points) values
  ('black','payment',0), ('black','punctuality',0), ('black','refreshments',0), ('black','attitude',0), ('black','custom',0),
  ('red',  'payment',0), ('red',  'punctuality',0), ('red',  'refreshments',0), ('red',  'attitude',0), ('red',  'custom',0),
  ('white','payment',0), ('white','punctuality',0), ('white','refreshments',0), ('white','attitude',0), ('white','custom',0)
on conflict (team_id, category) do nothing;

-- ── ROW LEVEL SECURITY ──

alter table matches      enable row level security;
alter table events       enable row level security;
alter table bonus_points enable row level security;
alter table player_cards enable row level security;

-- Public read access for all tables
create policy "Public read matches"      on matches      for select using (true);
create policy "Public read events"       on events       for select using (true);
create policy "Public read bonus"        on bonus_points for select using (true);
create policy "Public read player_cards" on player_cards for select using (true);

-- Allow anon to insert/update (admin password checked client-side)
-- For a tournament this small, anon write is acceptable.
-- To harden: replace with Supabase Auth or Edge Function.
create policy "Anon write matches"      on matches      for all using (true) with check (true);
create policy "Anon write events"       on events       for all using (true) with check (true);
create policy "Anon write bonus"        on bonus_points for all using (true) with check (true);
create policy "Anon write player_cards" on player_cards for all using (true) with check (true);

-- ── REALTIME ──
-- Enable realtime on matches and events (do this in Supabase dashboard too)
alter publication supabase_realtime add table matches;
alter publication supabase_realtime add table events;
