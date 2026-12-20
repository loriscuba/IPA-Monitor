-- Nuovi puntamenti dopo il passaggio alle organizzazioni IpaMedia (dicembre 2026).
-- Solo dati di configurazione dello schema ipamonitor.

update ipamonitor.app set repo = 'IpaMedia-BeachIN/BeachIn' where id = 'beachin';
update ipamonitor.app set repo = 'IpaMedia-GymIN/GymIN' where id = 'gymin';
insert into ipamonitor.app (id, nome, repo, attiva, supabase_ref)
values ('nestin', 'NestIN', 'IpaMedia-NestIN/NestIN', true, 'nemjmipsxwgjsbydjwlx')
on conflict (id) do update set repo = excluded.repo, supabase_ref = excluded.supabase_ref, attiva = true;

-- Siti: i vecchi indirizzi loriscuba.github.io rispondono 404.
update ipamonitor.siti set url = 'https://ipamedia-beachin.github.io/BeachIn/'
  where app_id = 'beachin' and url = 'https://loriscuba.github.io/BeachIn/';
update ipamonitor.siti set url = 'https://ipamedia-gymin.github.io/GymIN/'
  where app_id = 'gymin' and url = 'https://loriscuba.github.io/GymIN/';
insert into ipamonitor.siti (app_id, nome, url)
select v.* from (values
  ('beachin', 'Produzione (VM Oracle)', 'https://158-178-144-127.sslip.io/'),
  ('gymin',   'Cloudflare Pages',       'https://gymin.pages.dev/'),
  ('nestin',  'NestIN (gestionale)',    'https://nestin.ipamedia.it/'),
  ('nestin',  'NestApp (famiglie)',     'https://nestapp.ipamedia.it/')
) v(app_id, nome, url)
where not exists (select 1 from ipamonitor.siti s where s.url = v.url);

-- Link: repository spostati nelle organizzazioni.
update ipamonitor.link set url = replace(url, 'github.com/loriscuba/BeachIn/', 'github.com/IpaMedia-BeachIN/BeachIn/')
  where url like 'https://github.com/loriscuba/BeachIn/%';
update ipamonitor.link set url = replace(url, 'github.com/loriscuba/GymIN/', 'github.com/IpaMedia-GymIN/GymIN/')
  where url like 'https://github.com/loriscuba/GymIN/%';
insert into ipamonitor.link (app_id, gruppo, nome, url, ordine)
select v.* from (values
  ('gymin',  'Hosting e deploy', 'Cloudflare Pages',     'https://dash.cloudflare.com/?to=/:account/pages/view/gymin', 40),
  ('nestin', 'Hosting e deploy', 'Workflow Pubblica',    'https://github.com/IpaMedia-NestIN/NestIN/actions/workflows/pages.yml', 10),
  ('nestin', 'Hosting e deploy', 'Workflow Backup DB',   'https://github.com/IpaMedia-NestIN/NestIN/actions/workflows/backup-db.yml', 20),
  ('nestin', 'Hosting e deploy', 'Workflow Migrazioni',  'https://github.com/IpaMedia-NestIN/NestIN/actions/workflows/migrate-db.yml', 30)
) v(app_id, gruppo, nome, url, ordine)
where not exists (select 1 from ipamonitor.link l where l.url = v.url);
