DROP TABLE IF EXISTS staging_gamma.data_quality_crm_interactions_gold__data_quality_crm_interactions_gold ON CLUSTER serving SYNC



DROP TABLE IF EXISTS gamma.data_quality_crm_interactions_gold ON CLUSTER serving SYNC




SELECT database, name FROM system.tables WHERE name LIKE 'data_quality_crm_interactions_gold%' OR name LIKE '%crm_interactions_partitioned_gold%'