SELECT database, name FROM system.tables
WHERE name LIKE '%contact_coverage_with_refog_gold%'
   OR name LIKE '%crm_smart_actions_gold%'
   OR name LIKE '%crm_interactions_gold%';




DROP TABLE IF EXISTS staging_gamma.contact_coverage_with_refog_gold__contact_coverage_with_refog_gold ON CLUSTER serving SYNC;
DROP TABLE IF EXISTS staging_gamma.crm_smart_actions_gold__crm_smart_actions_gold ON CLUSTER serving SYNC;
DROP TABLE IF EXISTS gamma.crm_smart_actions_gold ON CLUSTER serving SYNC;
DROP TABLE IF EXISTS staging_gamma.crm_interactions_gold__crm_interactions_gold ON CLUSTER serving SYNC;