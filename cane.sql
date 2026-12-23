for s in grafana_grafana grafana_prometheus; do echo "== $s"; sudo docker service inspect $s --format 'update={{json .UpdateStatus}}'; sudo docker service logs --tail 20 --no-trunc $s 2>&1 | tail -20; done








sudo docker service update --force --detach=false grafana_grafana
sudo docker service ps grafana_grafana --no-trunc --format '{{.Node}}\t{{.CurrentState}}\t{{.Error}}' | head -4