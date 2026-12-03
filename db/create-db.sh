#!/usr/bin/env bash
# ---------------------------------------------------------------
#  Create the "app" database, load schema.df, start the DB server.
#  Run inside a PROENV shell ($DLC/bin/proenv).
# ---------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p data

if [ -f data/app.db ]; then
  echo "Database already exists: data/app.db"
else
  echo "Creating empty database..."
  prodb data/app empty

  echo "Loading schema.df ..."
  _progres -b -db data/app -1 -p load-schema.p
fi

echo "Starting database server on port 20000 ..."
proserve data/app -S 20000

echo
echo "Done. Stop it later with:  proshut db/data/app -by"
