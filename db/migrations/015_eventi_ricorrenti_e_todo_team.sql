-- TEDxLerici HUB · migrazione 015 — eventi ricorrenti e to-do/note dei team
-- Da eseguire UNA VOLTA nel SQL Editor di Supabase (si può rilanciare senza danni). Richiede la 003.
-- 1) events.series: identificatore della serie di un evento ricorrente (null = evento singolo).
-- 2) team_items: to-do e note di ogni team. Accesso: superadmin, team lead, membri del team e chi ha l'accesso concesso.
do $$ begin
  if to_regprocedure('public.hub_can_team(text)') is null then raise exception 'Esegui prima la migrazione 003.'; end if;
end $$;

alter table public.events add column if not exists series text;
create index if not exists events_series_idx on public.events (series);

create table if not exists public.team_items (
  id    bigint primary key,
  team  text not null,
  kind  text not null check (kind in ('todo','note')),
  t     text not null check (length(t) between 1 and 4000),
  done  boolean not null default false,
  due   text,
  who   text,
  "by"  text,
  d     text
);
alter table public.team_items enable row level security;
drop policy if exists tdo_all on public.team_items;
create policy tdo_all on public.team_items for all to authenticated
  using (public.hub_can_team(team)) with check (public.hub_can_team(team));
grant select, insert, update, delete on public.team_items to authenticated;

notify pgrst, 'reload schema';
