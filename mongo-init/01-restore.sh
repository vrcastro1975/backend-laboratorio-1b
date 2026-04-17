#!/bin/bash
set -e

echo "[mongo-init] Restaurando backup airbnb..."
mongorestore --drop --db airbnb /opt/app
echo "[mongo-init] Restauracion completada."
