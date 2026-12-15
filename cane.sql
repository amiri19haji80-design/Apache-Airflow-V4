python - <<'EOF'
p = "/tmp/expire_batch.py"
s = open(p).read()
old_locks = 'locks = cat.load_table(("core_meta", "pull_locks")).scan().to_arrow().to_pylist()'
new_locks = ('_all = cat.load_table(("core_meta", "pull_locks")).scan().to_arrow().to_pylist()\n'
             '_released = {r["lock_id"] for r in _all if r.get("released_at")}\n'
             'locks = [r for r in _all if r.get("acquired_at") and r["lock_id"] not in _released]\n'
             'print(f"active (unreleased) locks in pull_locks: {len(locks)}")')
old_hits = '    hits = [r for r in locks if any(str(v) in ids for v in r.values())]'
new_hits = ('    hits = [r for r in locks if str(r.get("snapshot_id")) in ids]\n'
            '    for h in hits[:3]:\n'
            '        print("   active lock:", h.get("dag_id"), h.get("task_name"), "acquired", h.get("acquired_at"))')
assert old_locks in s and old_hits in s, "pattern not found, nothing changed"
open(p, "w").write(s.replace(old_locks, new_locks).replace(old_hits, new_hits))
print("patched")
EOF


python /tmp/expire_batch.py plan gamma.client_contribution_event_driven gamma.legacy.rates_core gamma.crm_interactions_gold