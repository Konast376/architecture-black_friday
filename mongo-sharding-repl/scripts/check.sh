#!/bin/bash

docker compose exec -T shard1 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard1s1 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1s1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard1s2 mongosh --port 27018 --quiet --eval "print('Количество документов в shard1s2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"

docker compose exec -T shard2 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard2s1 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2s1 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"
docker compose exec -T shard2s2 mongosh --port 27017 --quiet --eval "print('Количество документов в shard2s2 = ' + db.getSiblingDB('somedb').helloDoc.countDocuments())"

echo "Проверка распределения документов по шардам и общее количество"
docker compose exec -T mongos mongosh --port 27017 --quiet --eval "db.getSiblingDB('somedb').helloDoc.getShardDistribution()"