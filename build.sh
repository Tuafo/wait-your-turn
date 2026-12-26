#!/usr/bin/env bash
# build.sh <who> <command> [args...]   low priority; one build at a time, two while enough memory is free (settings.sh)
here=$(cd "$(dirname "$0")" && pwd); . "$here/lock.sh"; lock_usage "$@"; . "$here/settings.sh"
who=$1; shift; lock_wait "$who" build build2; nice -n 10 "$@"
