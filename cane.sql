SELECT
  countIf(employee_name IS NULL) AS null_employee,
  countIf(employee_name IS NOT NULL) AS with_employee
FROM gamma.crm_interactions_gold
WHERE keep_duplicates = 0