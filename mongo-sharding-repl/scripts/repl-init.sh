#!/bin/bash

echo "Инициализация replica set для config-серверов"
docker compose exec -T config-server1 mongosh --port 27019 --quiet --eval "
rs.initiate({
  _id: 'cfgReplSet',
  members: [
    { _id: 0, host: 'config-server1:27019' },
    { _id: 1, host: 'config-server2:27019' },
    { _id: 2, host: 'config-server3:27019' }
  ]
})
"

echo "Инициализация replica set для shard1"
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval "
rs.initiate({
  _id: 'shard1ReplSet',
  members: [
    { _id: 0, host: 'shard1:27018' },
    { _id: 1, host: 'shard1s1:27018' },
    { _id: 2, host: 'shard1s2:27018' }
  ]
})
"

echo "Инициализация replica set для shard2"
docker compose exec -T shard2 mongosh --port 27017 --quiet --eval "
rs.initiate({
  _id: 'shard2ReplSet',
  members: [
    { _id: 0, host: 'shard2:27017' },
    { _id: 1, host: 'shard2s1:27017' },
    { _id: 2, host: 'shard2s2:27017' }
  ]
})
"

echo "Ожидание выбора primary для каждого репликасета"
sleep 5

echo "Перезапуск mongos, чтобы он подхватил новый config‑репликасет"
docker compose restart mongos
sleep 10

echo "Проверка доступности mongos"
docker compose exec -T mongos mongosh --port 27017 --eval "db.runCommand({ping:1})" || exit 1

echo "Добавление шардов и настройка шардирования"
docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
sh.addShard("shard1ReplSet/shard1:27018")
sh.addShard("shard2ReplSet/shard2:27017")
sh.enableSharding("somedb")
sh.shardCollection("somedb.helloDoc", { "age": "hashed" })
sh.status()
EOF