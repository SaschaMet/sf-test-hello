# Spec: hello.sh prints `hello, world`

## Goal
`hello.sh` prints `hello, world` instead of `hello`.
TDD order: update the expected text in `test.sh` first (test fails), then change `hello.sh` (test passes).

## Current state
- `hello.sh:2` — `echo "hello"`.
- `test.sh:4` — `[ "$(sh ./hello.sh)" = "hello" ] || { ... exit 1; }`.

## Modify list
1. `test.sh` — change the expected string on line 4 from `"hello"` to `"hello, world"`.
   Check: `sh ./test.sh` exits non-zero before step 2.
2. `hello.sh` — change line 2 to `echo "hello, world"`.
   Check: `sh ./test.sh` exits 0.

## Proposed diff
```diff
--- a/test.sh
+++ b/test.sh
@@ -1,4 +1,4 @@
 #!/bin/sh
 # Check for the fixture: hello.sh must print the greeting.
 set -eu
-[ "$(sh ./hello.sh)" = "hello" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
+[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
--- a/hello.sh
+++ b/hello.sh
@@ -1,2 +1,2 @@
 #!/bin/sh
-echo "hello"
+echo "hello, world"
```

## Constraints
- POSIX sh only.
- No new files (this spec is the only new file, added by the planner).

## Out of scope
- Everything else in the repo, including `TASK.md` and `.factory/`.

## Acceptance criteria
1. Given the changed `hello.sh`, When `sh ./hello.sh` runs, Then it prints exactly `hello, world`.
   Check: `[ "$(sh ./hello.sh)" = "hello, world" ] && echo OK`
2. Given both changes, When `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
3. Given the implementation branch, When diffed against the spec commit, Then only `hello.sh` and `test.sh` changed.
   Check: `git diff --name-only <spec-commit>..HEAD` lists exactly `hello.sh` and `test.sh`.
4. Given the test change alone, When `sh ./test.sh` runs against the old `hello.sh`, Then it exits non-zero (TDD red step).
   Check: `git stash` of `hello.sh` only, or run the test before editing `hello.sh`; expect `rc=1`.
