-- TEDxLerici HUB · migrazione 011 — i team lead modificano tutte le task del proprio team
-- Da eseguire UNA VOLTA nel SQL Editor di Supabase (si può rilanciare senza danni). Richiede la 006.
-- Aggiunge una regola di UPDATE su tasks: superadmin su tutte, team lead sulle task del proprio team.
-- Se le regole esistenti già lo consentono non cambia nulla (le regole si sommano).
do $$ begin
  if to_regprocedure('public.hub_is_sa()') is null then raise exception 'Esegui prima la migrazione 006.'; end if;
end $$;

create or replace function public.hub_is_lead_of(tm text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'lead' and p.team = tm)
$$;

drop policy if exists tasks_lead_upd on public.tasks;
create policy tasks_lead_upd on public.tasks for update to authenticated
  using (public.hub_is_sa() or public.hub_is_lead_of(team))
  with check (public.hub_is_sa() or public.hub_is_lead_of(team));

notify pgrst, 'reload schema';
