#!/bin/bash

set -e

MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)
MYSQL_PASSWORD=$(openssl rand -hex 16)

cp .env.example .env
cp api/.env.example api/.env

sed -i "s/change\-me\-root/$MYSQL_ROOT_PASSWORD/g" .env
sed -i "s/change-me/$MYSQL_PASSWORD/g" .env
sed -i "s/change-me/$MYSQL_PASSWORD/g" api/.env

docker compose up -d --build
