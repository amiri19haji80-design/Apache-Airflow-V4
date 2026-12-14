sudo docker service inspect arcane_manager --format '{{range .Spec.TaskTemplate.ContainerSpec.Env}}{{println .}}{{end}}' | grep -i -E 'db|database|postgres|ssl' | sed -E 's#(://[^:]+:)[^@]+@#\1***@#; s#(PASSWORD=).*#\1***#'
sudo docker service inspect arcane_manager --format '{{json .Spec.TaskTemplate.ContainerSpec.Secrets}}'

which psql; sudo docker image ls | grep -i -E 'postgres|psql'