git diff --stat origin/dev origin/master -- dags/crm_interactions.yaml projects/interactions sources/apex sources/crm



git log --remotes --source -S "BBG" --date=short --format="%h %ad %an %S %s" --name-only

git log --remotes --source -3 --date=short --format="%h %ad %an %S %s" -- factory


SELECT * FROM (
  WITH
    nuc AS (
      SELECT arrayJoin(JSONExtractKeys(formatRow('JSONEachRow', *))) AS name
      FROM (
        SELECT * FROM s3(factory, url='https://ecs-s3-uk-direct.uk.net.intra/uk-prd-s3-v2-dfactory-p/production/gold/crm_interactions/**', format='Parquet')
        WHERE _path NOT LIKE '%spark-staging%' AND _path NOT LIKE '%_temporary%'
        LIMIT 1
      )
    ),
    core AS (
      SELECT name FROM system.columns
      WHERE database = 'gamma' AND table = 'crm_interactions_gold'
    )
  SELECT 'only in Nucleus' AS side, name FROM nuc WHERE name NOT IN (SELECT name FROM core)
  UNION ALL
  SELECT 'only in Core' AS side, name FROM core WHERE name NOT IN (SELECT name FROM nuc)
)
ORDER BY side, name




SELECT
  src, ym,
  sumIf(n, side = 'core')    AS core_rows,
  sumIf(n, side = 'nucleus') AS nucleus_rows,
  core_rows - nucleus_rows   AS diff
FROM (
  SELECT 'core' AS side, interaction_source AS src, toYYYYMM(interaction_date) AS ym, count() AS n
  FROM gamma.crm_interactions_gold
  WHERE interaction_source IN ('CRM+', 'BBG Chat')
  GROUP BY src, ym
  UNION ALL
  SELECT 'nucleus', interaction_source, toYYYYMM(toDate(interaction_date)), count()
  FROM s3(factory, url='https://ecs-s3-uk-direct.uk.net.intra/uk-prd-s3-v2-dfactory-p/production/gold/crm_interactions/**', format='Parquet')
  WHERE _path NOT LIKE '%spark-staging%' AND _path NOT LIKE '%_temporary%'
    AND interaction_source IN ('CRM+', 'BBG Chat')
  GROUP BY 2, 3
)
GROUP BY src, ym
HAVING diff != 0
ORDER BY src, ym