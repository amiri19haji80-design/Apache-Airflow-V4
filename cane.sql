cd ~/work/core
ls src/core/ops src/core/airflow
grep -rnE "def (build|make|create)_.*dag|df_ops|PythonOperator" src/core/ops/dags.py src/core/airflow/*.py | head -30
grep -rnE "^\s*(layer|module|engine|operator):" ~/work/pipelines-prd/sources ~/work/pipelines-prd/projects --include=*.yaml | awk -F: '{print $3":"$4}' | sort | uniq -c | sort -rn | head -20