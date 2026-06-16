#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/../.."
docker compose -f infra/docker/docker-compose.prod.yml pull || true
docker compose -f infra/docker/docker-compose.prod.yml up -d --build
docker compose -f infra/docker/docker-compose.prod.yml exec -T api npx prisma migrate deploy
