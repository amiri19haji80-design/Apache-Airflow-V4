PHASE 3 - Build. Follow EXACTLY. Inputs stay READ-ONLY.
Outputs (overwrite only these): build3.py, interactions_2_0_full.tds, interactions_2_0_full.tdsx, report3.md

STEP 1 - Base: start from a fresh copy of 2.0's .tds (work_2_0). Keep its <connection>, <relation>, <metadata-records> EXACTLY.

STEP 2 - Captions: for every mapped column in mapping_v2.csv, set the 2.0 <column> caption to the 1.0 display name (1.0 caption if present, else 1.0 local name without brackets). If the 2.0 <column> element does not exist, create it with name=[v2_local_name], datatype and role from 2.0 metadata-records, and that caption. Leave the 7 2.0-only columns unchanged.

STEP 3 - Per-column properties: copy from the 1.0 column to its mapped 2.0 column: hidden, role (dimension/measure), default-format, aliases, sort. Do NOT copy datatype. If type_changed=yes, still copy hidden/aliases/caption, but skip role and default-format and list it in report section C.

STEP 4 - Copy the 9 calculated fields, the 2 datasource filters, the 13 folders and the manual sort from 1.0. Keep calc internal names unchanged.
In every formula, filter, folder item and sort: replace each field reference [v1_local_name] with [v2_local_name] using mapping_v2.csv.
- Match whole bracketed tokens only, exact text including the brackets.
- Also replace it when it appears inside a qualified name like [something].[v1_local_name].
- Do not change anything else in the formula text.

STEP 5 - No <extract> element. Set the datasource caption to: Interactions 2.0

STEP 6 - Validate:
  a. Output re-parses as valid XML.
  b. Every [field] referenced in every formula/filter/folder exists in the output as a column or calc. List missing.
  c. No mapped 1.0 local name remains in any formula/filter/folder/sort. List any leftovers.
  d. Counts 1.0 vs output: calcs, filters, folders, hidden, aliases, sorts.
  e. Zip the .tds alone into interactions_2_0_full.tdsx. Confirm 1 file in the zip.

STEP 7 - Write report3.md with EXACTLY these sections and print it to screen:
  ## A. Counts (6d)
  ## B. Validation (6a, 6b, 6c, 6e)
  ## C. TYPE-RISK: for EVERY calc and filter that references a type_changed field: name | field | v1 type -> v2 type | full formula or full filter XML AFTER rewrite. Also list columns where role/default-format was skipped.
  ## D. The 2 datasource filters: full XML after rewrite, including all member values.
  ## E. Permission calcs: full formula after rewrite of [CIA Permission ...] and [UserSupervisors ...] calcs.
  ## F. For each type_changed column: v2 name | v2 type | 5 distinct sample values are NOT available offline, so instead print the 2.0 metadata-record local-type and remote-type.
STOP after STEP 7.