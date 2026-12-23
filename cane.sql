FIX TASK. Python stdlib script. Edit ONLY interactions_2_0_full.tds. Change nothing else.

1. Backup: copy interactions_2_0_full.tds to interactions_2_0_full_before_lodfix.tds.

2. Add 2 new <column> elements at the END of the existing <column> block (directly after the last calculated-field column, before <column-instance>):
   <column caption="LOD key - employee_name" datatype="string" name="[Calculation_9000000000000000001]" role="dimension" type="nominal" hidden="true"><calculation class="tableau" formula='IFNULL([employee_name], "__NULL__")' /></column>
   <column caption="LOD key - call_id" datatype="string" name="[Calculation_9000000000000000002]" role="dimension" type="nominal" hidden="true"><calculation class="tableau" formula='IFNULL([call_id], "__NULL__")' /></column>
   STOP if either name already exists in the file.

3. In EVERY calculated-field formula, replace the LOD dimension:
   - "{ FIXED [employee_name]" (any whitespace between "{", "FIXED" and "[") -> same text with [Calculation_9000000000000000001]
   - "{ FIXED [call_id]" (same whitespace rule) -> same text with [Calculation_9000000000000000002]
   Only the field inside the FIXED declaration changes. Do not touch any other [employee_name] or [call_id] in the formulas.

4. Report:
   a. Each changed calc: name + caption + full formula BEFORE and AFTER.
   b. Any OTHER LOD expression (FIXED / INCLUDE / EXCLUDE) in any calc that was NOT changed: name + caption + full formula.
   c. Total number of replacements (expect at least 2).

5. Validate: valid XML; 0 missing field refs; filter count = 2; column count = backup + 2; child tag order unchanged.
6. Re-zip interactions_2_0_full.tdsx (1 file). STOP.