-- TEDxLerici HUB · migrazione 012 — schede speaker con punti (checklist per fase)
-- Da eseguire UNA VOLTA nel SQL Editor di Supabase (si può rilanciare senza danni). Richiede la 003.
-- Una riga per speaker; i punti (fase, titolo, scadenza, responsabile, completato) stanno in "pts" (jsonb).
-- Accesso (lettura e scrittura): superadmin, team lead, membri del team Speaker e chi ha l'accesso concesso.
do $$ begin
  if to_regprocedure('public.hub_can_team(text)') is null then raise exception 'Esegui prima la migrazione 003.'; end if;
end $$;

create table if not exists public.speakers (
  id    bigint primary key,
  name  text not null check (length(name) between 1 and 80),
  talk  text,
  email text,
  phone text,
  owner text,
  notes text,
  pts   jsonb not null default '[]'::jsonb,
  "by"  text,
  d     text
);
alter table public.speakers enable row level security;
drop policy if exists spk_all on public.speakers;
create policy spk_all on public.speakers for all to authenticated
  using (public.hub_can_team('SP')) with check (public.hub_can_team('SP'));
grant select, insert, update, delete on public.speakers to authenticated;

notify pgrst, 'reload schema';
