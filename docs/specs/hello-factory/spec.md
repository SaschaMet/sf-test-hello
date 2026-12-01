# Spec: hello.sh prints `hello, factory`

## Goal
`hello.sh` prints `hello, factory` instead of `hello, world`.
TDD order: update the expected text in `test.sh` first (test fails), then change `hello.sh` (test passes).

## Current state
- `hello.sh:2` — `echo "hello, world"`.
- `test.sh:4` — `[ "$(sh ./hello.sh)" = "hello, world" ] || { ... exit 1; }`.
- `TASK.md` still describes the earlier `hello, world` task. It is stale data, not this task's source; the kickoff is. Leave it untouched.

## Modify list
1. `test.sh` — change the expected string on line 4 from `"hello, world"` to `"hello, factory"`.
   Check: `sh ./test.sh` exits non-zero before step 2.
2. `hello.sh` — change line 2 to `echo "hello, factory"`.
   Check: `sh ./test.sh` exits 0.

## Proposed diff
```diff
--- a/test.sh
+++ b/test.sh
@@ -1,4 +1,4 @@
 #!/bin/sh
 # Check for the fixture: hello.sh must print the greeting.
 set -eu
-[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
+[ "$(sh ./hello.sh)" = "hello, factory" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
--- a/hello.sh
+++ b/hello.sh
@@ -1,2 +1,2 @@
 #!/bin/sh
-echo "hello, world"
+echo "hello, factory"
```

## Constraints
- POSIX sh only.
- No new files (this spec is the only new file, added by the planner).

## Out of scope
- Everything else in the repo, including `TASK.md`, `docs/specs/hello-world/` and `.factory/`.

## Acceptance criteria
1. Given the changed `hello.sh`, When `sh ./hello.sh` runs, Then it prints exactly `hello, factory`.
   Check: `[ "$(sh ./hello.sh)" = "hello, factory" ] && echo OK`
2. Given both changes, When `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
3. Given the implementation branch, When diffed against the spec commit, Then only `hello.sh` and `test.sh` changed.
   Check: `git diff --name-only <spec-commit>..HEAD` lists exactly `hello.sh` and `test.sh`.
4. Given the test change alone, When `sh ./test.sh` runs against the old `hello.sh`, Then it exits non-zero (TDD red step).
   Check: run the test after editing `test.sh` and before editing `hello.sh`; expect `rc=1`.
