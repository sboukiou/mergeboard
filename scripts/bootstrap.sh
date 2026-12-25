#!/bin/bash

set -e

MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)
MYSQL_PASSWORD=$(openssl rand -hex 16)

echo "Setting up the Environment ..."

if [ ! -f .env ]; then
  cp .env.example .env
  sed -i "s/change\-me\-root/$MYSQL_ROOT_PASSWORD/g" .env
  sed -i "s/change-me/$MYSQL_PASSWORD/g" .env
else
  echo "[INFO]: .env File already exists!"
fi

if [ ! -f api/.env ]; then
  cp api/.env.example api/.env
  sed -i "s/change-me/$MYSQL_PASSWORD/g" api/.env
  echo "[INFO]: api/.env File already exists!"
fi

echo "Starting the containers ..."

docker compose up -d --build
