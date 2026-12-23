sudo docker node ls
for s in grafana_grafana grafana_prometheus; do echo "== $s"; sudo docker service ps $s --no-trunc --format '{{.Node}}\t{{.DesiredState}}\t{{.CurrentState}}\t{{.Error}}' | head -6; sudo docker service inspect $s --format 'replicas={{.Spec.Mode.Replicated.Replicas}} constraints={{json .Spec.TaskTemplate.Placement.Constraints}}'; sudo docker service logs --tail 15 $s 2>&1 | tail -15; done


sudo docker service inspect grafana_grafana --format '{{range .Spec.TaskTemplate.ContainerSpec.Mounts}}{{.Type}} {{.Source}} -> {{.Target}}{{println}}{{end}}'
sudo docker service inspect grafana_grafana --format '{{range .Spec.TaskTemplate.ContainerSpec.Env}}{{println .}}{{end}}' | cut -d= -f1



airflow config get-value database sql_alchemy_conn 2>&1 | sed -E 's#//[^@]*@#//***@#'
env | grep -oE "^(AIRFLOW_CONN_[A-Z0-9_]+|AIRFLOW__SECRETS__[A-Z_]+|DF_[A-Z0-9_]+|S3_[A-Z0-9_]+|POLARIS_[A-Z0-9_]+)" | sort
airflow connections list -o plain 2>&1 | awk '{print $1, $2}' | head -30
for m in psycopg2 sqlalchemy pyiceberg boto3; do python -c "import $m; print('$m', $m.__version__)" 2>&1 | tail -1; done
airflow pools list 2>&1 | grep -i core_ops





cd ~/work/core
ls src/core/ops/
grep -nE "^def run_|^from|^import" src/core/ops/dags.py | head -40
grep -rnE "def run_maintenance|retention|expire_snapshots|orphan" src/core --include=*.py | grep -v test | head -25
grep -rnE "AIRFLOW_CONN|BaseHook|get_connection|Variable\.get|os\.environ\[" src/core --include=*.py | grep -v test | head -25


