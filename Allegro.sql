SELECT hostName() AS host, database, name
FROM clusterAllReplicas('serving', system.tables)
WHERE name LIKE '%contact_coverage_with_refog_gold%'
ORDER BY host, database, name



SELECT count() FROM gamma.crm_interactions_gold