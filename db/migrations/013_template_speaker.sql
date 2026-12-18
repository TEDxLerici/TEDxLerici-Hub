-- TEDxLerici HUB · migrazione 013 — template dei punti speaker modificabile dall'app
-- Da eseguire UNA VOLTA nel SQL Editor di Supabase (si può rilanciare senza danni). Richiede la 006 e la 011.
-- Consente a superadmin e team lead Speaker di salvare l'impostazione 'speaker_template' in hub_settings
-- (le regole esistenti per 'main_event' non cambiano; la lettura è già aperta agli utenti autenticati).
do $$ begin
  if to_regprocedure('public.hub_is_sa()') is null then raise exception 'Esegui prima la migrazione 006.'; end if;
  if to_regprocedure('public.hub_is_lead_of(text)') is null then raise exception 'Esegui prima la migrazione 011.'; end if;
end $$;

drop policy if exists set_spk_ins on public.hub_settings;
drop policy if exists set_spk_upd on public.hub_settings;
create policy set_spk_ins on public.hub_settings for insert to authenticated
  with check (k = 'speaker_template' and (public.hub_is_sa() or public.hub_is_lead_of('SP')));
create policy set_spk_upd on public.hub_settings for update to authenticated
  using (k = 'speaker_template' and (public.hub_is_sa() or public.hub_is_lead_of('SP')))
  with check (k = 'speaker_template' and (public.hub_is_sa() or public.hub_is_lead_of('SP')));

notify pgrst, 'reload schema';
