DROP TABLE IF EXISTS staging_gamma.crm_interactions_gold__crm_interactions_gold ON CLUSTER serving SYNC

DROP TABLE IF EXISTS gamma.crm_interactions_gold ON CLUSTER serving SYNC



SELECT database, name FROM system.tables WHERE name LIKE 'crm_interactions_gold%'



git switch fix/crm-nucleus-sync-1218
git fetch origin
git merge --ff-only origin/dev
git branch -D hotfix/crm-sync-prd
git push origin --delete hotfix/crm-sync-prd