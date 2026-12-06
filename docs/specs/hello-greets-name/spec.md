# Spec: hello.sh greets a name given as argument

## Goal
`hello.sh` takes an optional name as its first argument.
- `sh ./hello.sh Ada` prints `hello, Ada`.
- `sh ./hello.sh` (no argument) still prints `hello, world`.

TDD order: add the new test case to `test.sh` first (test fails), then change `hello.sh` (test passes).

## Current state
- `hello.sh:2` — `echo "hello, world"`; it ignores arguments.
- `test.sh:4` — checks only the no-argument case: `[ "$(sh ./hello.sh)" = "hello, world" ] || { ... exit 1; }`.
- `test.sh` runs with `set -eu`, so any failing check exits non-zero.

## Modify list
1. `test.sh` — keep line 4 unchanged; add one line that checks `sh ./hello.sh Ada` prints `hello, Ada`.
   Check: `sh ./test.sh` exits non-zero before step 2.
2. `hello.sh` — print `hello, ${1:-world}`. The `${1:-world}` form is safe under `set -u` callers and defaults to `world` when the argument is missing or empty.
   Check: `sh ./test.sh` exits 0.

## Proposed diff
```diff
--- a/test.sh
+++ b/test.sh
@@ -2,3 +2,4 @@
 # Check for the fixture: hello.sh must print the greeting.
 set -eu
 [ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
+[ "$(sh ./hello.sh Ada)" = "hello, Ada" ] || { echo "hello.sh did not greet the given name" >&2; exit 1; }
--- a/hello.sh
+++ b/hello.sh
@@ -1,2 +1,2 @@
 #!/bin/sh
-echo "hello, world"
+echo "hello, ${1:-world}"
```

## Constraints
- POSIX sh only.
- No new files besides this spec.

## Out of scope
- Extra arguments beyond the first (ignored).
- Quoting or escaping of special characters in the name beyond what `echo` does.
- Everything else in the repo, including `TASK.md`, `.factory/` and `docs/specs/hello-world/`.

## Acceptance criteria
All checks run in the container from `/workspace`: `docker exec <container> sh -lc "<check>"`.

1. Given the changed `hello.sh`, When `sh ./hello.sh Ada` runs, Then it prints exactly `hello, Ada`.
   Check: `[ "$(sh ./hello.sh Ada)" = "hello, Ada" ] && echo OK` prints `OK`.
2. Given the changed `hello.sh`, When `sh ./hello.sh` runs without an argument, Then it prints exactly `hello, world`.
   Check: `[ "$(sh ./hello.sh)" = "hello, world" ] && echo OK` prints `OK`.
3. Given the changed `test.sh`, When it is read, Then it checks both the no-argument case and the `Ada` case.
   Check: `grep -c 'sh ./hello.sh' test.sh` prints `2` and `grep -q 'hello, Ada' test.sh && echo OK` prints `OK`.
4. Given both changes, When `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
5. Given the new `test.sh` and the old `hello.sh` (`echo "hello, world"`), When `sh ./test.sh` runs, Then it exits non-zero (TDD red step).
   Check: `printf '#!/bin/sh\necho "hello, world"\n' > /tmp/old-hello.sh && sed 's#sh ./hello.sh#sh /tmp/old-hello.sh#' test.sh > /tmp/red-test.sh; sh /tmp/red-test.sh; echo rc=$?` prints `rc=1`.
6. Given the implementation branch, When diffed against the spec commit, Then only `hello.sh` and `test.sh` changed.
   Check (host): `git diff --name-only <spec-commit>..HEAD` lists exactly `hello.sh` and `test.sh`.
