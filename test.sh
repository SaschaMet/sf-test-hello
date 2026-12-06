#!/bin/sh
# Check for the fixture: hello.sh must print the greeting.
set -eu
[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
[ "$(sh ./hello.sh Ada)" = "hello, Ada" ] || { echo "hello.sh did not greet the given name" >&2; exit 1; }
