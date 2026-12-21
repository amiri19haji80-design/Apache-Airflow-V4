sudo systemctl restart docker
sudo systemctl status docker --no-pager | head -5







sudo docker node ls | grep 144307
sudo docker service ls | grep -i click








SELECT hostName() AS host, uptime() AS up_seconds FROM clusterAllReplicas('serving', system.one)