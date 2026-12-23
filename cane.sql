SELECT src,
  sumIf(n, side = 'core')    AS core_rows,
  sumIf(n, side = 'nucleus') AS nucleus_rows,
  core_rows - nucleus_rows   AS diff,
  round(core_rows / nullIf(nucleus_rows, 0) * 100, 2) AS pct
FROM (
  SELECT 'core' AS side, interaction_source AS src, count() AS n
  FROM gamma.crm_interactions_gold GROUP BY src
  UNION ALL
  SELECT 'nucleus', interaction_source, count()
  FROM s3(factory, url='https://ecs-s3-uk-direct.uk.net.intra/uk-prd-s3-v2-dfactory-p/production/gold/crm_interactions/**', format='Parquet')
  WHERE _path NOT LIKE '%spark-staging%' AND _path NOT LIKE '%_temporary%'
  GROUP BY 2
)
GROUP BY src
ORDER BY src



SELECT count() AS total_rows, max(interaction_date) AS latest_interaction, max(last_update_date) AS last_load
FROM gamma.crm_interactions_gold