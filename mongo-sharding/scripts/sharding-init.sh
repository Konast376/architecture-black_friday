#!/bin/bash

echo "Инициализация replica set для config-server"
docker compose exec -T config-server mongosh --port 27019 --quiet --eval "
rs.initiate({
  _id: 'cfgReplSet',
  members: [{ _id: 0, host: 'config-server:27019' }]
})
"

echo "Инициализация replica set для shard1"
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval "
rs.initiate({
  _id: 'shard1ReplSet',
  members: [{ _id: 0, host: 'shard1:27018' }]
})
"

echo "Инициализация replica set для shard2"
docker compose exec -T shard2 mongosh --port 27017 --quiet --eval "
rs.initiate({
  _id: 'shard2ReplSet',
  members: [{ _id: 0, host: 'shard2:27017' }]
})
"

echo "Рестартим mongos"
docker compose restart mongos
sleep 5

echo "Проверяем доступность mongos"
docker compose exec -T mongos mongosh --port 27017 --eval "db.runCommand({ping:1})" || exit 1

echo "Настройка шардирования через mongos."
docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
sh.addShard("shard1ReplSet/shard1:27018")
sh.addShard("shard2ReplSet/shard2:27017")
sh.enableSharding("somedb")
sh.shardCollection("somedb.helloDoc", { "age": "hashed" })
sh.status()
exit
EOF