#!/usr/bin/env bash
# Manage a dir-browser instance.
# Usage: ./run-instance.sh <env-file> [compose-args...]
#
# Examples:
#   ./run-instance.sh movies.env                  # start/restart instance
#   ./run-instance.sh movies.env logs -f          # follow its logs
#   ./run-instance.sh movies.env down             # tear it down
#
# The compose project name is derived from the env file name:
#   movies.env -> dirbrowser-movies
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <env-file> [compose-args...]" >&2
    echo "Example: $0 movies.env             # start instance" >&2
    echo "         $0 movies.env logs -f    # follow logs" >&2
    echo "         $0 movies.env ps         # check status" >&2
    echo "         $0 movies.env down       # stop and remove instance" >&2
    exit 1
fi

ENV_FILE=$1
shift

if [ ! -f "$ENV_FILE" ]; then
    echo "Error: env file '$ENV_FILE' not found" >&2
    exit 1
fi

# Strip leading dot, strip .env suffix, strip trailing .env
BASENAME=$(basename "$ENV_FILE")
BASENAME=${BASENAME#.}
BASENAME=${BASENAME%.env}
PROJECT="dirbrowser-${BASENAME}"

# Default action: start (or recreate) the instance
if [ $# -eq 0 ]; then
    set -- up -d --build
fi

exec docker compose --env-file "$ENV_FILE" -p "$PROJECT" "$@"
