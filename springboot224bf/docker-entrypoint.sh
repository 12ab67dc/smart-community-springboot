#!/bin/sh
set -eu

mkdir -p "$APP_UPLOAD_DIR"
if [ ! -f "$APP_UPLOAD_DIR/.initialized" ]; then
  cp -a /app/seed-upload/. "$APP_UPLOAD_DIR"/
  touch "$APP_UPLOAD_DIR/.initialized"
fi

exec java -jar /app/app.jar
