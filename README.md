# TEDxLerici-Hub
## Database (Supabase)

Gli script SQL sono in `db/migrations/` e vanno eseguiti **una volta**, in ordine, nel SQL Editor di Supabase **prima** di pubblicare la versione dell'app che li usa:

1. `001_assegnatari_e_commenti.sql` — più persone per task, modifica/eliminazione commenti
2. `002_id_task_profilo_appunti_suggerimenti.sql` — ID task (#001), profilo personale, appunti riunione, task suggerite da approvare
3. `003_aree_team_e_fogli.sql` — aree di lavoro dei team, fogli condivisi, accessi extra, tesoreria con password (cambiabile dal superadmin con `select public.tes_set_password('NuovaPassword');`)
4. `004_colonne_fogli_e_eventi_online.sql` — colonne aggiunte/rimosse nei fogli, eventi in presenza/online con link della call
5. `005_eventi_creatore_orari_persone.sql` — chi ha creato l'evento, orario di fine, team coinvolti, persone dedicate e email aggiunte a mano
6. `006_sezioni_segnalazioni_task.sql` — sezioni aggiunte dai team (eliminabili solo dal superadmin), segnalazioni della pagina Debug, creatore delle task, data dell'evento principale
7. `007_fix_segnalazioni_superadmin.sql` — correzione: il superadmin può completare/archiviare le segnalazioni del Debug (da eseguire dopo la 006)

Si possono rilanciare senza danni. Senza la 002 / 003 l'app funziona comunque, ma le nuove funzioni restano spente.

## Email automatiche per i nuovi eventi

Quando si crea un evento (o un meeting) l'app chiama `api/send-event.js`, che invia una email con titolo, data, ora, luogo
(in presenza / online con link della call) e descrizione, più un invito `.ics` per il calendario.
Destinatari: se l'evento è per "Tutta la crew" tutte le persone dei 4 team; se è per un team (o per i team di un meeting) solo le persone di quel team. Chi non ha un team e gli ospiti non ricevono nulla. Le persone senza email nel profilo vengono segnalate all'organizzatore. L'invito e il file `.ics` riportano chi ha creato l'evento (note e organizzatore del calendario). Chi crea l'evento non riceve l'invito ma, sempre, un promemoria a parte con i dettagli e l'elenco di chi è stato invitato.
Li ricava il server dal database: dal browser si mandano solo gli id dei team e delle persone scelte (più, a mano, al massimo 10 indirizzi email validati).

**Pannello evento** (richiede la migrazione 005): l'evento ha titolo, data, orario di inizio e fine, modalità e luogo (link se online), team coinvolti (singoli team o "Tutta la crew"), eventuali persone dedicate (dall'elenco o con email a mano) e descrizione. Alla creazione la email parte in automatico. Solo chi ha creato l'evento può modificarlo (matita ✎ nella scheda): se cambia qualcosa compare la spunta «Avvisa di nuovo» e, se non è spuntata, l'app chiede se avvisare comunque; l'email di aggiornamento elenca cosa è cambiato e l'invito `.ics` aggiorna lo stesso evento nel calendario. Senza la 005 l'app funziona come prima (modifica ai team lead del team e al superadmin).

Su Vercel, *Project → Settings → Environment Variables* (poi *Redeploy*):

| Variabile | Valore |
|---|---|
| `RESEND_API_KEY` | chiave API di [Resend](https://resend.com) |
| `MAIL_FROM` | mittente, es. `TEDxLerici HUB <hub@tuodominio.it>` (dominio verificato su Resend) |

Senza queste variabili l'evento viene salvato normalmente e l'app avvisa che l'email non è configurata.

## Novità di interfaccia (richiedono la migrazione 006)

- **Fogli**: il `+` in fondo alle colonne aggiunge una colonna, la `×` sull'intestazione la toglie, la barra «+ Aggiungi riga» sotto la tabella aggiunge una riga e il cestino compare passando sulla riga (con «Annulla» per 7 secondi).
- **Sezioni dei team**: «+ Nuova sezione» nelle schede del team crea un foglio nuovo (Voce, Stato, Responsabile, Scadenza, Note) che si può rinominare; solo il superadmin può eliminarlo.
- **Task**: aprendo una task si vede la scheda; solo chi l'ha creata può modificarla (matita ✎), gli altri commentano. Le task vecchie senza creatore seguono le regole di prima.
- **Debug**: tutti possono fare una segnalazione (titolo, categoria, dettagli); il superadmin scrive le note e con «✓ Completata» la segna in verde e la manda nell'Archivio.
- **Panoramica**: la data del TEDx Main Event si cambia con la matita (team lead e superadmin).
- La sezione File non è più nel menu (i dati restano nel database).

## Timeline e mobile

- La **Timeline** va da oggi a dicembre 2028 (settimane, mesi o trimestri); il pulsante «Oggi» riporta all'inizio e le task già concluse si mostrano con la casella «Mostra anche le concluse».
- Su telefono: timeline con colonna compatta, calendario a puntini con l'elenco degli eventi del mese, tabelle Utenti e Debug a schede, riepiloghi in griglia e campi a 16 px (niente zoom automatico su iPhone).



## Mobile (≤700 px) e Panoramica

- Barra di navigazione in basso a pillola (Home, Team, Timeline, Calendario, Altro): solo la voce attiva mostra l'etichetta. "Altro" apre un foglio con Task, Meeting, aree team, Utenti e permessi, Debug, Impostazioni, Esci.
- Stile pulito chiaro/scuro: un solo pulsante primario per schermata (nero in chiaro, bianco in scuro), gli altri sono bordati; l'effetto vetro è solo sulla barra.
- Panoramica: in alto la riga del **TEDx Main Event** con la data (matita solo per il superadmin), sotto la card **"Il tuo prossimo evento"**: il primo evento futuro in cui sei coinvolto (persona dedicata, tuo team, tutta la crew, oppure creato da te); dietro la card spunta quello successivo.
- Migrazione **008** (`db/migrations/008_data_evento_solo_superadmin.sql`): la data dell'evento main è modificabile in database solo dal superadmin (richiede la 006). L'app funziona anche senza.

### Mobile: ritocchi
- Evento e task si aprono sempre come **scheda di sola lettura**; la matita (creatore) apre la **schermata di modifica a tutto schermo**.
- Timeline su mobile senza legenda in fondo.
- Vista orizzontale: stesso layout mobile (barra compatta al centro, niente sidebar) anche oltre 900 px di larghezza.
- Area dello stato/notch: sfondo continuo sotto l'orologio (safe-area) e `theme-color` che segue il tema chiaro/scuro.

## Meeting e OdG: note personali, script, prossima riunione

- **Prossima riunione**: in cima alla pagina, l'OdG della prima riunione futura del calendario (punti fissi, proposte dei team, note «Punto OdG»).
- **Note personali**: le vede solo l'autore. Si scrivono, si classificano (Commento, Punto OdG, Decisione, Da fare) e si salvano; poi si possono **applicare a un evento** del calendario (con conferma): da lì la nota è letta da tutti i membri nella scheda dell'evento e il calendario mostra «N note applicate». L'autore può toglierla dall'evento. Le note «Punto OdG» applicate all'evento di un meeting entrano nel suo ordine del giorno. Gli ospiti non vedono le note applicate.
- **Script delle riunioni**: scelta della riunione, caricamento di file `.txt/.md/.vtt/.srt` (tempi e numerazione dei sottotitoli vengono rimossi) o testo incollato; resta il pulsante «Suggerisci task con Claude».
- Migrazione **009** (`db/migrations/009_note_personali.sql`, richiede la 006): tabella `pnotes` con RLS (privata all'autore finché non ha un evento). Senza migrazione l'app avvisa e non salva le note.
- Le vecchie «note private di team» non sono più mostrate; le proposte già fatte all'OdG restano nell'ordine del giorno.

## Utenti e permessi, Debug

- **Utenti e permessi** è visibile solo a superadmin e team lead (membri e ospiti non la vedono, nemmeno aprendo il link).
  - Superadmin, tre schede: **Utenti** (filtro per ruolo, ricerca, ruolo e team per persona, conferme per Superadmin/Ospite, avviso «Senza team»), **Vista team lead** (esattamente ciò che vede un team lead nel suo team, con selettore del team) e **Matrice permessi**.
  - Team lead: vede solo le card dei propri team (membri, aggiunta/rimozione, accesso all'area ai membri di altri team) e la matrice permessi.
- **Debug**: filtri per categoria e «Le mie», ricerca nel testo, conferma «Nota salvata», pulsante «Copia aperte» (il superadmin copia l'elenco delle segnalazioni aperte da incollare dove serve). Nessuna nuova migrazione.


### Mobile: look "Music"
Su mobile l'app usa grigio di sistema (chiaro/nero), rosso come accento, titoli grandi, tab bar flottante con etichette e card "prossimo evento" a gradiente rosso. Solo CSS: nessuna migrazione.


### Timeline editabile, team e task interne (migrazione 010)
- Trascina il bordo sinistro/destro di una barra della timeline per cambiare inizio/fine (solo se puoi modificare la task).
- Tolto l'ID numerico (#001) da tutta l'interfaccia.
- Nella dashboard di ogni team c'è la timeline con le sole attività del team.
- Le task create dalla pagina del team nascono **interne**: le vedono team, team lead e superadmin. Spuntando «Mostra nella timeline principale» diventano pubbliche. Serve `db/migrations/010_task_interne_team.sql`.

### Timeline: mesi precedenti, ordine, collegamenti · permessi lead (migrazione 011)
- «← Mesi precedenti» estende la timeline di 3 mesi indietro (Reimposta per tornare); selettore dell'ordine (inizio, scadenza, team; di default cronologico); interruttore «Collegamenti» che disegna le frecce tra task dipendenti.
- Il team lead modifica tutte le task del proprio team (anche create da altri); il superadmin tutte. Serve `db/migrations/011_lead_modifica_task_team.sql`.

### Schede speaker (migrazione 012)
Nel team Speaker c'è la scheda «🗂 Schede speaker»: elenco a sinistra, scheda a destra con contatti, referente, avanzamento complessivo e i punti per fase (Contatto, Contenuti, Prove, Logistica). Si crea una scheda da «+ Nuovo speaker» (parte dal template di 11 punti, oppure vuota); ogni punto si spunta, si rinomina, ha data e responsabile, si elimina, e se ne aggiungono altri in ogni fase. Serve `db/migrations/012_schede_speaker.sql`. Accesso: superadmin, team lead, membri Speaker e chi ha l'accesso concesso; la scheda la elimina il creatore, il lead Speaker o il superadmin.

### Template punti speaker modificabile (migrazione 013)
Dalla scheda «Schede speaker», il pulsante «⚙ Template punti» (superadmin e team lead Speaker) permette di rinominare, riordinare, eliminare e aggiungere i punti che ricevono le nuove schede, o di ripristinare quello predefinito. Le schede esistenti non cambiano (usa «Aggiungi i punti mancanti del template»). Serve `db/migrations/013_template_speaker.sql` (richiede la 011).

### Card utente, stato task, link Meet per team (migrazione 014)
- Cliccando un avatar (liste, team, task) si apre la **scheda persona**: ruolo, team, email e telefono (con link per scrivere, chiamare, WhatsApp; nascosti agli ospiti), task aperte e prossimi eventi.
- **Stato task manuale:** nelle righe (e nel modale) si può impostare Da iniziare / In corso / Completata, oppure lasciare «Automatico» (calcolato dalle date). Colonna `tasks.status`.
- **Link Meet fisso per team:** il team lead (o il superadmin) lo imposta dal pulsante «🔗 Link Meet» nella pagina del team; viene proposto da solo negli eventi e nelle riunioni online. Serve `db/migrations/014_stato_task_e_link_meet.sql` (richiede la 006 e la 011).

## Eventi ricorrenti e To-do/note di team (migrazione 015)

Esegui `db/migrations/015_eventi_ricorrenti_e_todo_team.sql` nel SQL Editor di Supabase (richiede 003; la 014 va eseguita prima).

- **Ricorrenza eventi**: nel modale evento "Ripetizione" (settimanale, ogni 2 settimane, mensile) + "Ripeti fino al" (max 12 mesi, max 60 occorrenze). Gli eventi della serie condividono `events.series`. Mensile: se il giorno non esiste nel mese si usa l'ultimo giorno. La mail parte solo per la prima occorrenza. Modificando/eliminando un evento di una serie viene chiesto se applicare a questo, ai successivi o a tutta la serie.
- **To-do e note di team**: tab "✅ To-do e note" in ogni team (tabella `team_items`), visibile a chi ha accesso al team.

## Organigramma, scheda persona e filtri

- **Organigramma** (voce "Organigramma" nel menu): Superadmin → Team lead → Membri → Ospiti. Un team lead può rimuovere dal team solo i membri, non altri team lead; il superadmin può tutto.
- **Scheda persona**: contatti, ruolo/responsabilità, "Risponde a" e tipi di accesso (area del team, accessi aggiuntivi, sola lettura per gli ospiti). Non mostra più task ed eventi.
- **Filtri**: il filtro per team della Timeline è ora nella schermata principale (chip sopra il diagramma). La colonna laterale resta solo per la navigazione delle aree/cartelle dei team.
- Nessuna migrazione SQL richiesta.

## Visualizza come (solo superadmin)

Nel menu laterale (su mobile: "Altro") il superadmin trova "Visualizza come": Superadmin, Team lead, Membro, Ospite (per lead e membro si sceglie anche il team). L'app mostra menu, viste e permessi di quel ruolo; un banner giallo ricorda l'anteprima e "Torna superadmin" ricarica l'app. Attenzione: le modifiche fatte in anteprima vengono comunque salvate a nome del superadmin. Nessuna migrazione SQL.
