#!/bin/sh
set -eu
[ "$#" -eq 0 ] && set -- sleep infinity
exec "$@"
