#!/bin/bash

echo "🚀 Starting Fineract containers with docker compose..."
docker compose up -d

echo "🛠️  Checking and initializing databases if needed..."
./init_fineract_db.sh
