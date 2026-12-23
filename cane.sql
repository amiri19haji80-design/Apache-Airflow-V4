PHASE 4 - Type fixes. Edit ONLY interactions_2_0_full.tds. Change NOTHING else. Use a small Python script; do not edit by hand.

FIX 1 - calc [Calculation_2583377362209951750] (caption "with Research?"):
  in its formula replace exactly:  [m360_is_leaver] = FALSE
  with exactly:                    [m360_is_leaver] = "False"

FIX 2 - calc [Calculation_4975070221386375177] (caption "Active/Leaver"):
  in its formula replace exactly:  = 9999
  with exactly:                    = 2099

FIX 3 - datasource filter on column [keep_duplicates]:
  in its <groupfilter> change  member="false"  to  member="0"

FIX 4 - <column> elements [keep_duplicates] and [m360_is_corporate_sponsor]:
  set role="dimension" and type="nominal". Do not touch datatype or anything else.

Each replacement must happen EXACTLY ONCE. If any find count is not exactly 1, STOP and report it without writing the file.

Then:
- Validate: valid XML, 0 missing field refs.
- Re-zip interactions_2_0_full.tdsx (1 file).
- Print AFTER the fix: full formula of both calcs, full XML of the keep_duplicates filter, full XML of the 2 <column> elements from FIX 4.
STOP.