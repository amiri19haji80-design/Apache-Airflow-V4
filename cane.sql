SELECT
  count() AS total_rows,
  toTypeName(any(m360_is_leaver)) AS leaver_type,
  groupUniqArray(m360_is_leaver) AS leaver_vals,
  countIf(isNull(m360_is_leaver)) AS leaver_nulls,
  toTypeName(any(keep_duplicates)) AS keepdup_type,
  groupUniqArray(keep_duplicates) AS keepdup_vals,
  countIf(isNull(keep_duplicates)) AS keepdup_nulls,
  toTypeName(any(m360_is_corporate_sponsor)) AS sponsor_type,
  groupUniqArray(m360_is_corporate_sponsor) AS sponsor_vals,
  toTypeName(any(adage_current_valid_to)) AS valid_to_type,
  max(adage_current_valid_to) AS valid_to_max,
  countIf(toYear(adage_current_valid_to) >= 2100) AS valid_to_far_future,
  groupUniqArray(disabled) AS disabled_vals
FROM gamma.crm_interactions_gold