#!/bin/bash

echo "Проверки задания 2 (Шардирование)"
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"

docker compose exec -T shard2 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"

echo "Проверка распределения документов по шардам и общее количество"
docker compose exec -T mongos mongosh --port 27017 --quiet --eval "db.getSiblingDB('somedb').helloDoc.getShardDistribution()"


echo "Проверки задания 3 (Репликация)"
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard1s1 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1s1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard1s2 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1s2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"

docker compose exec -T shard2 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard2s1 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2s1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard2s2 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2s2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"


echo "Проверки задания 4 (Кэширование)"
echo "Проверка скорости выполнения запроса в первый раз"
curl -w "Time: %{time_total}s\n" -o /dev/null -s http://localhost:8080/helloDoc/users

echo "Проверка скорости выполнения запроса во второй раз"
curl -w "Time: %{time_total}s\n" -o /dev/null -s http://localhost:8080/helloDoc/users