#!/bin/sh
# Check for the fixture: hello.sh must print the greeting.
set -eu
[ "$(sh ./hello.sh)" = "Hello, friend!" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
