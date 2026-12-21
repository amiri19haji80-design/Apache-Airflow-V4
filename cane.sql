sudo docker service update --force clickhouse_keeper-1
sudo docker service update --force clickhouse_clickhouse-1
sudo docker service ls | grep -i click