sudo docker stack ls
sudo docker service ls --format '{{.Name}}\t{{.Image}}\t{{.Replicas}}' | grep -iE "postgres|pg|airflow|db"
sudo docker service ps grafana_grafana --no-trunc --format '{{.CurrentState}}\t{{.Error}}' | head -5
sudo docker service ps grafana_prometheus --no-trunc --format '{{.CurrentState}}\t{{.Error}}' | head -5





cd ~/work/core
grep -rnE "OPS_DAG_IDS|OPS_POOL|OpsDag\(" src/core | grep -v "^src/core/ops/dags.py:4[6-9][0-9]\|^src/core/ops/dags.py:50" | head -20
python -c "import psycopg2; print('psycopg2', psycopg2.__version__)" 2>&1; python -c "import sqlalchemy; print('sqlalchemy', sqlalchemy.__version__)"


airflow connections list -o plain 2>/dev/null | grep -iE "postgres|grafana|polaris|s3" | awk '{print $1, $2}'