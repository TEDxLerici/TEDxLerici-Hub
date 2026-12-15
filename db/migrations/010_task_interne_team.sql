-- TEDxLerici HUB · migrazione 010 — task interne ai team
-- Da eseguire UNA VOLTA nel SQL Editor di Supabase (si può rilanciare senza danni).
-- Aggiunge tasks.internal: se true la task è interna al team e NON compare nella
-- timeline principale / calendario / panoramica (la vedono team, team lead e superadmin).
-- Se non la esegui l'app funziona, ma le task restano tutte pubbliche.
-- Nota: il nascondimento è applicato dall'app; non cambia le regole RLS esistenti.
alter table public.tasks add column if not exists internal boolean not null default false;
