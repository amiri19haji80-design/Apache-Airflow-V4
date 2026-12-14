psql "host=eurvlid34895.xmp.net.intra port=5432 dbname=postgres user=arcane_admin sslmode=require" -c "ALTER DATABASE arcane ALLOW_CONNECTIONS true;"


unset PGPASSWORD
sudo docker service update --force arcane_manager
sudo docker service update --force arcane_gateway



sudo docker service ls | grep arcane