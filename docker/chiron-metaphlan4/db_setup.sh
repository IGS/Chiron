#!/usr/bin/env bash
set -euo pipefail

IMAGE="chiron-metaphlan4:latest"
DB_INDEX="mpa_vJun23_CHOCOPhlAnSGB_202403"
DEFAULT_DB_DIR="$HOME/.cache/dbs/metaphlan/$DB_INDEX"
DB_DIR=$DEFAULT_DB_DIR

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    -d|--db-dir)
      DB_DIR="$2"
      shift 2
      ;;
    --db-dir=*)
      DB_DIR="${1#*=}"
      shift
      ;;
    -i|--index)
      DB_INDEX="$2"
      shift 2
      ;;
    --index=*)
      DB_INDEX="${1#*=}"
      shift
      ;;
    -h|--help)
      echo "Usage: $0 [--db-dir <str>] [--index <str>]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

mkdir -p "$DB_DIR"
DB_DIR="$(cd "$DB_DIR" && pwd -P)"
READY_FILE="$DB_DIR/.database-ready-$DB_INDEX"

docker image inspect "$IMAGE" >/dev/null

if [[ -f "$READY_FILE" ]]; then
  echo "MetaPhlAn database is already initialized in: $DB_DIR"
else
  echo "Installing MetaPhlAn database in: $DB_DIR"
  read -n 1 -r -p "This may take a while... Do you want to proceed? [y/N] " response
  echo
  if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi

  docker run --rm \
    --mount "type=bind,src=$DB_DIR,dst=/db" \
    --entrypoint /bin/sh "$IMAGE" \
    -c "metaphlan --install --bowtie2db /db --index '$DB_INDEX' &&
        touch '/db/.database-ready-$DB_INDEX'"

  echo "Database installation completed."
fi
