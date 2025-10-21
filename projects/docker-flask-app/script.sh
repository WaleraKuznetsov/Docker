#!/bin/bash
echo "Starting Flask + PostgreSQL application..."

# Останавливаем старые контейнеры
docker stop flask-app postgres-db 2>/dev/null
docker rm flask-app postgres-db 2>/dev/null

# Создаем сеть Docker
docker network create flask-network 2>/dev/null || true

# Запускаем PostgreSQL с init_db.sql
echo "Starting PostgreSQL..."
docker run -d --name postgres-db \
  --network flask-network \
  -e POSTGRES_DB=mydatabase \
  -e POSTGRES_USER=myuser \
  -e POSTGRES_PASSWORD=mypassword \
  -p 5432:5432 \
  -v $(pwd)/init_db.sql:/docker-entrypoint-initdb.d/init_db.sql \
  postgres:13-alpine

# Ждем запуска БД
echo "Waiting for database to start..."
sleep 10

# Проверяем, что база запустилась
docker exec postgres-db psql -U myuser -d mydatabase -c "SELECT 1;" >/dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "Database is ready!"
else
    echo "Database is not ready, waiting more..."
    sleep 5
fi

# Собираем Flask приложение
echo "Building Flask app..."
docker build -t flask-app .

# Запускаем Flask
echo "Starting Flask app..."
docker run -d --name flask-app \
  --network flask-network \
  -p 5000:5000 \
  flask-app

echo "Application started!"
echo "Check: http://localhost:5000"
echo ""
docker ps

# Показываем логи Flask для отладки
echo ""
echo "Flapp logs (waiting for connection...)"
sleep 2
docker logs flask-app
