#!/bin/bash

set -e

cd "$(dirname "$0")/.."
umask 077

echo "Setting up the environment ..."

if [ ! -e .env ] && [ ! -e api/.env ]; then
  MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)
  MYSQL_PASSWORD=$(openssl rand -hex 16)

  cp .env.example .env
  cp api/.env.example api/.env

  sed -i "s/change-me-root/$MYSQL_ROOT_PASSWORD/g" .env
  sed -i "s/change-me/$MYSQL_PASSWORD/g" .env
  sed -i "s/change-me/$MYSQL_PASSWORD/g" api/.env

  echo "[INFO] Environment files generated."
elif [ -f .env ] && [ -f api/.env ]; then
  echo "[INFO] Using existing environment files."
else
  echo "[ERROR] Incomplete environment configuration." >&2
  exit 1
fi

echo "Starting the containers ..."

docker compose up -d --build --wait
