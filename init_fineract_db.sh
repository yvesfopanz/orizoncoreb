#!/bin/bash

# Config
CONTAINER_NAME="fineract_backend_db_1"
MYSQL_USER="root"
MYSQL_PASSWORD="mysql"
DATABASES=("fineract_default" "fineract_tenants")

# Step 1: Wait for DB to be ready
echo "⏳ Waiting for DB container to be ready..."
until docker exec "$CONTAINER_NAME" mysqladmin ping -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent &> /dev/null; do
    sleep 2
done
echo "✅ Database container is ready."

# Step 2: Check/create DBs
for DB_NAME in "${DATABASES[@]}"; do
    echo "🔍 Checking for database '$DB_NAME'..."

    DB_EXISTS=$(docker exec "$CONTAINER_NAME" mysql -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" -N -s -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME='${DB_NAME}';")

    if [[ "$DB_EXISTS" == "$DB_NAME" ]]; then
        echo "✅ Database '$DB_NAME' already exists. No action needed."
    else
        echo "⚠️  Database '$DB_NAME' not found. Creating it now..."
        docker exec "$CONTAINER_NAME" mysql -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" -e "CREATE DATABASE ${DB_NAME};"
        echo "✅ Database '$DB_NAME' has been created successfully."
    fi
done
