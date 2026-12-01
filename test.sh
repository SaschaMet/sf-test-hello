#!/bin/sh
# Check for the fixture: hello.sh must print the greeting.
set -eu
[ "$(sh ./hello.sh)" = "hello, factory" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
