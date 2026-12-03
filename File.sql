WITH
  nuc AS (
    SELECT arrayJoin(JSONExtractKeys(formatRow('JSONEachRow', *))) AS name
    FROM (SELECT * FROM s3(<SAME s3 ARGS AS PARITY CHECK>) LIMIT 1)
  ),
  core AS (
    SELECT name FROM system.columns
    WHERE database = 'gamma' AND table = 'crm_interactions_gold'
  )
SELECT 'only in Nucleus' AS side, name FROM nuc WHERE name NOT IN (SELECT name FROM core)
UNION ALL
SELECT 'only in Core', name FROM core WHERE name NOT IN (SELECT name FROM nuc)
ORDER BY side, name