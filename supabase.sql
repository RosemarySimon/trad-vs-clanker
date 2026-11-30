-- Team Trad vs Team Clanker: reader votes
-- Paste this whole file into Supabase > SQL Editor and click Run. Running it again is safe.
--
-- How it's locked down:
--   * Visitors can't read or write the votes table directly (row level security is on, with no policies).
--   * They can only call two functions: cast_vote (add, change or clear their own vote)
--     and vote_totals (counts per question). Individual votes and voter IDs are never exposed.
--   * Each browser has a random voter ID, so one vote per browser per question.

create table if not exists public.votes (
  question_id text        not null,
  voter_id    uuid        not null,
  pos         smallint    not null check (pos between -2 and 2),  -- -2 full trad ... 2 full clanker
  updated_at  timestamptz not null default now(),
  primary key (question_id, voter_id)
);

alter table public.votes enable row level security;
revoke all on table public.votes from anon, authenticated;

-- Add, change or clear (p = null) one vote
create or replace function public.cast_vote(q text, p smallint, voter uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if q not in ('autonomy','evals','prds','code','prototypes','taste','pm-role') then
    raise exception 'Unknown question: %', q;
  end if;
  if voter is null then
    raise exception 'Missing voter ID';
  end if;
  if p is null then
    delete from public.votes where question_id = q and voter_id = voter;
    return;
  end if;
  if p < -2 or p > 2 then
    raise exception 'Position must be between -2 and 2';
  end if;
  insert into public.votes (question_id, voter_id, pos, updated_at)
  values (q, voter, p, now())
  on conflict (question_id, voter_id)
  do update set pos = excluded.pos, updated_at = now();
end;
$$;

-- Counts per question, never individual rows
-- (dropped first so re-running this file can change the columns it returns)
drop function if exists public.vote_totals();
create or replace function public.vote_totals()
returns table (question_id text, votes bigint, avg_pos numeric, trad bigint, fence bigint, clanker bigint, full_trad bigint, full_clanker bigint)
language sql
stable
security definer
set search_path = public
as $$
  select question_id,
         count(*)                           as votes,
         round(avg(pos), 3)                 as avg_pos,
         count(*) filter (where pos < 0)    as trad,
         count(*) filter (where pos = 0)    as fence,
         count(*) filter (where pos > 0)    as clanker,
         count(*) filter (where pos = -2)   as full_trad,
         count(*) filter (where pos = 2)    as full_clanker
  from public.votes
  group by question_id;
$$;

revoke all on function public.cast_vote(text, smallint, uuid) from public;
revoke all on function public.vote_totals() from public;
grant execute on function public.cast_vote(text, smallint, uuid) to anon, authenticated;
grant execute on function public.vote_totals() to anon, authenticated;

-- Handy for you (not for visitors): see the totals any time in the SQL Editor
-- select * from public.vote_totals();
-- Reset all votes before launch, if you've been testing:
-- truncate public.votes;
