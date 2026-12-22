#!/usr/bin/env bash
set -euo pipefail

IMAGE="chiron-humann3:latest"
METAPHLAN_DB_INDEX="mpa_vJun23_CHOCOPhlAnSGB_202403"
UNIREF_DB_INDEX="uniref90_diamond"
DEFAULT_DB_DIR="$HOME/.cache/dbs"
SKIP_VERIFICATION=0

DB_DIR="$DEFAULT_DB_DIR"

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
    -m|--metaphlan-db-index)
      METAPHLAN_DB_INDEX="$2"
      shift 2
      ;;
    --metaphlan-db-index=*)
      METAPHLAN_DB_INDEX="${1#*=}"
      shift
      ;;
    -u|--uniref-db-index)
      UNIREF_DB_INDEX="$2"
      shift 2
      ;;
    --uniref-db-index=*)
      UNIREF_DB_INDEX="${1#*=}"
      shift
      ;;
    -y)
      SKIP_VERIFICATION=1
      shift
      ;;
    -h|--help)
      echo "Usage: $0 [--db-dir <str>] [--metaphlan-db-index <str>] [-y]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

METAPHLAN_DB_DIR="$DB_DIR/metaphlan/$METAPHLAN_DB_INDEX"
HUMANN_DB_DIR="$DB_DIR/humann"

mkdir -p "$DB_DIR"
DB_DIR="$(cd "$DB_DIR" && pwd -P)"

METAPHLAN_DB_DIR="$DB_DIR/metaphlan/$METAPHLAN_DB_INDEX"
HUMANN_DB_DIR="$DB_DIR/humann"

mkdir -p "$METAPHLAN_DB_DIR" "$HUMANN_DB_DIR"

METAPHLAN_READY_FILE="$METAPHLAN_DB_DIR/.database-ready-$METAPHLAN_DB_INDEX"

METAPHLAN_READY_FILE="$METAPHLAN_DB_DIR/.database-ready-$METAPHLAN_DB_INDEX"
CHOCOPHLAN_READY_FILE="$HUMANN_DB_DIR/.database-ready-chocophlan"
UNIREF_READY_FILE="$HUMANN_DB_DIR/.database-ready-$UNIREF_DB_INDEX"
UTILITYMAPPING_READY_FILE="$HUMANN_DB_DIR/.database-ready-utilitymapping"

docker image inspect "$IMAGE" >/dev/null

if [[ -f "$METAPHLAN_READY_FILE" ]]; then
  echo "MetaPhlAn database is already initialized in: $METAPHLAN_DB_DIR"
else
  echo "Installing MetaPhlAn $METAPHLAN_DB_INDEX database in: $METAPHLAN_DB_DIR"
  response=y
  if [[ "$SKIP_VERIFICATION" == 0 ]]; then
    read -n 1 -r -p "Database is about 23.4 GB. This may take a while... Do you want to proceed? [y/N] " response
    echo
  fi
  if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi

  docker run --rm \
    --mount "type=bind,src=$METAPHLAN_DB_DIR,dst=/db" \
    --entrypoint /bin/sh "$IMAGE" \
    -c "metaphlan --install --bowtie2db /db --index '$METAPHLAN_DB_INDEX' &&
        touch '/db/metaphlan/.database-ready-$METAPHLAN_DB_INDEX'"

  echo "Metaphlan database installation completed."
fi

if [[ -f "$CHOCOPHLAN_READY_FILE" ]]; then
  echo "ChocoPhlAn database is already initialized in: $HUMANN_DB_DIR"
else
  echo "Installing ChocoPhlAn database in: $HUMANN_DB_DIR"
  if [[ "$SKIP_VERIFICATION" == 0 ]]; then
    read -n 1 -r -p "Database is about 32.3 GB. This may take a while... Do you want to proceed? [y/N] " response
    echo
  fi
  if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi

  docker run --rm \
    --mount "type=bind,src=$HUMANN_DB_DIR,dst=/db" \
    --entrypoint /bin/sh "$IMAGE" \
    -c "humann_databases --download chocophlan full /db --update-config yes &&
        touch '/db/.database-ready-chocophlan'"

  echo "ChocoPhlAn database installation completed."
fi

if [[ -f "$UNIREF_READY_FILE" ]]; then
  echo "UniRef database is already initialized in: $HUMANN_DB_DIR"
else
  echo "Installing UniRef $UNIREF_DB_INDEX database in: $HUMANN_DB_DIR"
  if [[ "$SKIP_VERIFICATION" == 0 ]]; then
    read -n 1 -r -p "Database is about 34GB. This may take a while... Do you want to proceed? [y/N] " response
    echo
  fi
  if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi

  docker run --rm \
    --mount "type=bind,src=$HUMANN_DB_DIR,dst=/db" \
    --entrypoint /bin/sh "$IMAGE" \
    -c "humann_databases --download uniref $UNIREF_DB_INDEX /db --update-config yes &&
        touch '/db/.database-ready-$UNIREF_DB_INDEX'"

  echo "UniRef database installation completed."
fi

if [[ -f "$UTILITYMAPPING_READY_FILE" ]]; then
  echo "Utility mapping database is already initialized in: $HUMANN_DB_DIR"
else
  echo "Installing utility mapping database in: $HUMANN_DB_DIR"

  if [[ "$SKIP_VERIFICATION" == 0 ]]; then
    read -n 1 -r -p "Database is about 2.7 GB. This will be quick. Do you want to proceed? [y/N] " response
    echo
  fi
  if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi

  docker run --rm \
    --mount "type=bind,src=$HUMANN_DB_DIR,dst=/db" \
    --entrypoint /bin/sh "$IMAGE" \
    -c "humann_databases --download utility_mapping full /db --update-config yes &&
        touch '/db/.database-ready-utilitymapping'"

  echo "Utility mapping database installation completed."
fi
