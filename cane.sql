FIX TASK. Python stdlib script. Edit ONLY interactions_2_0_full.tds.

1. First copy interactions_2_0_full.tds to interactions_2_0_full_before_reorder.tds (backup).
2. Reorder the DIRECT children of the top-level <datasource> to EXACTLY this tag order (same as 1.0, minus extract):
   document-format-change-manifest, repository-location, connection, aliases, column, column-instance, folders-common, layout, semantic-values, date-options, default-sorts, field-sort-info, filter, object-graph
   - Put ALL <column> elements contiguous in that slot: first the 2.0 base columns (current order), then the 9 calculated-field columns.
   - Keep the 2 <filter> elements in their current relative order.
   - If any child tag is NOT in the list above, STOP and report it without writing.
3. Copy the <field-sort-info> element from interactions_1_0.tds into the 'field-sort-info' slot. Rewrite bracketed field references inside it using mapping_v2.csv (same whole-token rule as Phase 3). Calc names stay unchanged.
4. Do not change any element's content except step 3.
5. Validate: valid XML; 0 missing field refs; filter count = 2; column count unchanged vs backup; print the new ordered list of direct child tags (with counts).
6. Re-zip interactions_2_0_full.tdsx (1 file). STOP.