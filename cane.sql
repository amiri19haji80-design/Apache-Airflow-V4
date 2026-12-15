for p in beta/ gamma/ alpha/; do
  echo "== $p"
  python s3_usage.py iceberg $p --keep-days 14 | head -16
done | tee expire_top_dec.txt