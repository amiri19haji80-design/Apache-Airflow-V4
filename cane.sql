python - <<'EOF'
p = "/tmp/expire_batch.py"
s = open(p).read()
anchor = '        print("   active lock:", h.get("dag_id"), h.get("task_name"), "acquired", h.get("acquired_at"))'
add = ('\n    if hits:\n'
       '        pinned = {str(h.get("snapshot_id")) for h in hits}\n'
       '        keep = keep + [x for x in drop if str(x.snapshot_id) in pinned]\n'
       '        drop = [x for x in drop if str(x.snapshot_id) not in pinned]\n'
       '        print(f"   keeping {len(pinned)} locked snapshot(s)")\n'
       '        hits = []')
assert s.count(anchor) == 1, "pattern not found, nothing changed"
open(p, "w").write(s.replace(anchor, anchor + add))
print("patched")
EOF





python /tmp/expire_batch.py apply gamma.legacy.rates_core gamma.crm_interactions_gold gamma.client_contribution_event_driven