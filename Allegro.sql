SELECT database, name, extract(engine_full, '''([^'']+)''') AS zk_path
FROM system.tables
WHERE database IN ('gamma', 'staging_gamma') AND engine LIKE 'Replicated%'
ORDER BY database, name