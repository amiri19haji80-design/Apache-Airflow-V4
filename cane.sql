SELECT
  count() AS total,
  countIf(interaction_date != toStartOfDay(interaction_date)) AS with_real_time
FROM s3(factory, url='https://ecs-s3-uk-direct.uk.net.intra/uk-prd-s3-v2-dfactory-p/production/gold/crm_interactions/**', format='Parquet', structure='interaction_date Nullable(DateTime64(9))')
WHERE _path NOT LIKE '%spark-staging%' AND _path NOT LIKE '%_temporary%'