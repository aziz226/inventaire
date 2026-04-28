-- =====================================================================
-- Patch rapide : ajoute les colonnes manquantes à la table `transactions`
-- Suffit si tu as déjà créé la table avec une ancienne version du schéma.
-- =====================================================================

alter table transactions
  add column if not exists contact_name text not null default '';

alter table transactions
  add column if not exists total numeric not null default 0;

alter table transactions
  add column if not exists item_count integer not null default 0;

alter table transactions
  add column if not exists notes text default '';

-- Signale à PostgREST de recharger son cache de schéma, sinon l'API
-- REST continuera à ignorer les nouvelles colonnes pendant quelques
-- minutes (ou jusqu'au prochain redémarrage).
notify pgrst, 'reload schema';

-- Vérification (optionnelle) : doit lister les 4 nouvelles colonnes.
select column_name, data_type
from information_schema.columns
where table_name = 'transactions'
  and column_name in ('contact_name','total','item_count','notes')
order by column_name;
