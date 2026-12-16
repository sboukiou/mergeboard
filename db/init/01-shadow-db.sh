#!/bin/bash

# Prisma's `migrate dev` checks migrations on a scratch "shadow" database.
# Root creates it here; the app user gets rights on that one database only.
# Runs once, on the first start of an empty volume. Must be executable.

set -eu

shadow_db="${MYSQL_DATABASE}_shadow"

# Case checks for env variables pasted onto the script only letters, digits, and _ characters.

for name in "$MYSQL_USER" "$shadow_db"; do
  case "$name" in
    "" | *[!A-Za-z0-9_]*)
      echo "01-shadow-db.sh: invalid name: $name" >&2
      exit 1
      ;;
  esac
done

mysql -uroot -p"$MYSQL_ROOT_PASSWORD" << SQL
CREATE DATABASE IF NOT EXISTS ${shadow_db};
GRANT ALL PRIVILEGES ON ${shadow_db}.* TO '${MYSQL_USER}'@'%';
SQL
