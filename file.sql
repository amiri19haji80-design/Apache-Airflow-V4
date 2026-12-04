getent hosts eurvlid36469.xmp.net.intra || echo "NOT RESOLVING"
grep -n -A15 "^qdi_apex:\|^apex:" /mnt/nfs/ci-cd/dags/core/src/core/mappings/config/golden_sources/databases.yaml