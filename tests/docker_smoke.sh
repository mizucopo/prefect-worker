#!/usr/bin/env bash
set -euo pipefail

image="${1:?image required}"
docker run --rm --network none --entrypoint sh -- "$image" -eu -c '
  docker --version
  prefect worker start --help
  gzip --version
  for major in 16 17 18; do
    for tool in psql pg_dump pg_dumpall; do
      test -x "/usr/lib/postgresql/$major/bin/$tool"
    done
  done
'
