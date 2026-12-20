#!/bin/bash
# PQS の書き込み先にする PostgreSQL 17 を Docker で起動する（名前は他と重ならない b2run-pqs-pg、127.0.0.1 の 55432 だけで受ける）
docker run -d --name b2run-pqs-pg \
  -e POSTGRES_USER=pqs -e POSTGRES_PASSWORD=pqs -e POSTGRES_DB=pqs \
  -p 127.0.0.1:55432:5432 postgres:17
