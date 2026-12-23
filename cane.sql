SELECT
  if(empty(c.src), n.src, c.src)                                  AS source,
  c.core_rows                                                     AS core_rows,
  n.nucleus_rows                                                  AS nucleus_rows,
  toInt64(c.core_rows) - toInt64(n.nucleus_rows)                  AS diff,
  round(c.core_rows / nullIf(n.nucleus_rows, 0) * 100, 2)         AS pct,
  c.min_date                                                      AS core_min_date,
  c.max_date                                                      AS core_max_date,
  c.last_load                                                     AS core_last_load
FROM
(
  SELECT ifNull(interaction_source, '(null)') AS src,
         count()                AS core_rows,
         min(interaction_date)  AS min_date,
         max(interaction_date)  AS max_date,
         max(last_update_date)  AS last_load
  FROM gamma.crm_interactions_gold
  GROUP BY src
) AS c
FULL OUTER JOIN
(
  SELECT ifNull(interaction_source, '(null)') AS src,
         count() AS nucleus_rows
  FROM s3(factory,
          url='https://ecs-s3-uk-direct.uk.net.intra/uk-prd-s3-v2-dfactory-p/production/gold/crm_interactions/**',
          format='Parquet',
          structure='interaction_source Nullable(String)')
  WHERE _path NOT LIKE '%spark-staging%' AND _path NOT LIKE '%_temporary%'
  GROUP BY src
) AS n
ON c.src = n.src
ORDER BY source