sudo docker service inspect grafana_gateway --format '{{range $k,$v := .Spec.Labels}}{{$k}}={{$v}}{{println}}{{end}}'
sudo docker service inspect grafana_grafana --format '{{range .Spec.TaskTemplate.ContainerSpec.Configs}}{{.ConfigName}} -> {{.File.Name}}{{println}}{{end}}'
ls -la /mnt/nfs/grafana/provision/datasources/ /mnt/nfs/grafana/provision/dashboards/ /mnt/nfs/grafana/provision/alerts/






cd ~/work/core
grep -n "def retention_path" src/core/mappings/location.py
grep -rn "boto3.client\|def s3_client\|def _s3" src/core --include=*.py | grep -v test | head -10







