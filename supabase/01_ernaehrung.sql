-- AIAX App: Datenspeicher (einmal im Supabase SQL Editor ausführen)
-- Eine Tabelle für alle Dokumente der App. Jede Zeile gehört genau einem Nutzer.

create table if not exists public.docs (
  user_id    uuid        not null default auth.uid() references auth.users(id) on delete cascade,
  coll       text        not null,
  id         text        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, coll, id)
);

-- Schutzregeln: Jeder sieht und ändert nur seine eigenen Zeilen.
alter table public.docs enable row level security;

drop policy if exists "docs lesen"    on public.docs;
drop policy if exists "docs anlegen"  on public.docs;
drop policy if exists "docs aendern"  on public.docs;
drop policy if exists "docs loeschen" on public.docs;

create policy "docs lesen"    on public.docs for select to authenticated using ((select auth.uid()) = user_id);
create policy "docs anlegen"  on public.docs for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "docs aendern"  on public.docs for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "docs loeschen" on public.docs for delete to authenticated using ((select auth.uid()) = user_id);

revoke all on public.docs from anon;
grant select, insert, update, delete on public.docs to authenticated;
