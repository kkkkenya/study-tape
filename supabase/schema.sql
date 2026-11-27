-- Study Tape sync: one row per planner document, private to its owner.
create table if not exists public.study_tape_docs (
  user_id uuid not null references auth.users(id) on delete cascade,
  key text not null,
  data jsonb,
  deleted boolean not null default false,
  client_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);
create index if not exists study_tape_docs_user_updated on public.study_tape_docs (user_id, updated_at);
alter table public.study_tape_docs enable row level security;
create policy "own docs: read" on public.study_tape_docs for select using (auth.uid() = user_id);
create policy "own docs: insert" on public.study_tape_docs for insert with check (auth.uid() = user_id);
create policy "own docs: update" on public.study_tape_docs for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own docs: delete" on public.study_tape_docs for delete using (auth.uid() = user_id);
-- server clock decides "changed since", so devices with wrong clocks still sync
create or replace function public.study_tape_docs_touch() returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists study_tape_docs_touch on public.study_tape_docs;
create trigger study_tape_docs_touch before insert or update on public.study_tape_docs for each row execute function public.study_tape_docs_touch();
