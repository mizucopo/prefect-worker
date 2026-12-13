#!/usr/bin/env bash
set -euo pipefail

version="$(cat version)"
if [[ -z "$version" || "$(sed -n 's/^ARG PREFECT_IMAGE_TAG=//p' Dockerfile)" != "$version" ]]; then
  echo "Dockerfile PREFECT_IMAGE_TAG must match version." >&2
  exit 1
fi

for required in \
  'https://apt.postgresql.org/pub/repos/apt' \
  'https://www.postgresql.org/media/keys/ACCC4CF8.asc' \
  postgresql-client-16 postgresql-client-17 postgresql-client-18; do
  if ! grep -Fq -- "$required" Dockerfile; then
    echo "Missing Dockerfile requirement: $required" >&2
    exit 1
  fi
done

shopt -s nullglob
shellcheck -- .github/scripts/*.sh scripts/*.sh tests/*.sh
