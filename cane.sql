SELECT
  toString(groupUniqArray(m360_is_leaver)) AS leaver_vals,
  toString(groupUniqArray(keep_duplicates)) AS keepdup_vals,
  toString(groupUniqArray(m360_is_corporate_sponsor)) AS sponsor_vals,
  toString(groupUniqArray(disabled)) AS disabled_vals,
  countIf(keep_duplicates = 0) AS keepdup_0_rows,
  countIf(adage_current_valid_to = toDate32('2099-01-01')) AS valid_to_2099,
  countIf(adage_current_valid_to >= toDate32('2090-01-01') AND adage_current_valid_to != toDate32('2099-01-01')) AS valid_to_other_future,
  countIf(isNotNull(adage_current_valid_to)) AS valid_to_not_null
FROM gamma.crm_interactions_gold