-- TEDxLerici HUB · migrazione 014 — stato manuale delle task e link Meet per team
-- Da eseguire UNA VOLTA nel SQL Editor di Supabase (si può rilanciare senza danni). Richiede la 006 e la 011.
-- 1) tasks.status: null = automatico (dalle date); altrimenti 'todo' | 'run' | 'done'.
-- 2) hub_settings: i team lead salvano il link Meet fisso del proprio team (chiave 'meet_<TEAM>'), il superadmin tutti.
do $$ begin
  if to_regprocedure('public.hub_is_sa()') is null then raise exception 'Esegui prima la migrazione 006.'; end if;
  if to_regprocedure('public.hub_is_lead_of(text)') is null then raise exception 'Esegui prima la migrazione 011.'; end if;
end $$;

alter table public.tasks add column if not exists status text;
alter table public.tasks drop constraint if exists tasks_status_chk;
alter table public.tasks add constraint tasks_status_chk check (status is null or status in ('todo','run','done'));

drop policy if exists set_meet_ins on public.hub_settings;
drop policy if exists set_meet_upd on public.hub_settings;
create policy set_meet_ins on public.hub_settings for insert to authenticated
  with check (k like 'meet\_%' and (public.hub_is_sa() or public.hub_is_lead_of(substr(k, 6))));
create policy set_meet_upd on public.hub_settings for update to authenticated
  using (k like 'meet\_%' and (public.hub_is_sa() or public.hub_is_lead_of(substr(k, 6))))
  with check (k like 'meet\_%' and (public.hub_is_sa() or public.hub_is_lead_of(substr(k, 6))));

notify pgrst, 'reload schema';
