sudo docker service update --force --detach=false grafana_gateway
sudo docker service inspect grafana_gateway --format '{{json .Endpoint.Ports}} {{range .Spec.Labels}}{{.}} {{end}}'
ls -la /mnt/nfs/grafana/provision/ /mnt/nfs/grafana/provision/dashboard-json/ | head -30






echo "$DF_PIPELINES_ROOT"
find "$DF_PIPELINES_ROOT" -maxdepth 4 -iname "*retention*" 2>/dev/null



cd ~/work/core
grep -nE "^class |^def |enabled|engine|keep_days|older_than|max_age|quota" src/core/ops/retention.py | head -40