for p in alpha/ beta/ gamma/; do
  for d in 14 7; do
    echo "== $p keep $d days"
    python s3_usage.py iceberg $p --keep-days $d | tail -8
  done
done | tee expire_estimate_dec.txt