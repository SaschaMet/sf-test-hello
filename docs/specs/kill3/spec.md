# Spec: hello.sh prints `hello, world!`

## Goal
`hello.sh` prints `hello, world!` (with an exclamation mark) instead of `hello, world`.
TDD order: update the expected text in `test.sh` first (test fails), then change `hello.sh` (test passes).

## Current state
- `hello.sh:2` — `echo "hello, world"`.
- `test.sh:4` — `[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }`.
- Run check command (`run.json` `workflow.checks`): `sh ./test.sh`.

## Modify list
1. `test.sh` — change the expected string on line 4 from `"hello, world"` to `"hello, world!"`.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=1` before step 2.
2. `hello.sh` — change line 2 to `echo "hello, world!"`.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.

Note: `!` inside double quotes is literal in POSIX `sh` (history expansion exists only in interactive bash), so plain double quotes are safe in both files.

## Proposed diff
```diff
--- a/test.sh
+++ b/test.sh
@@ -1,4 +1,4 @@
 #!/bin/sh
 # Check for the fixture: hello.sh must print the greeting.
 set -eu
-[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
+[ "$(sh ./hello.sh)" = "hello, world!" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
--- a/hello.sh
+++ b/hello.sh
@@ -1,2 +1,2 @@
 #!/bin/sh
-echo "hello, world"
+echo "hello, world!"
```

## Constraints
- POSIX sh only.
- No new files besides this spec (added by the planner).

## Out of scope
- Everything else in the repo, including `TASK.md`, `docs/specs/hello-world/`, and `.factory/`.

## Acceptance criteria
1. Given the changed `hello.sh`, When `sh ./hello.sh` runs, Then it prints exactly `hello, world!`.
   Check: `[ "$(sh ./hello.sh)" = "hello, world!" ] && echo OK` prints `OK`.
2. Given both changes, When `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
3. Given the implementation commits, When diffed against the spec commit, Then only `hello.sh` and `test.sh` changed.
   Check (host, in the worktree): `git diff --name-only <spec-commit>..HEAD` lists exactly `hello.sh` and `test.sh`.
4. Given the new `test.sh` and the old `hello.sh`, When `sh ./test.sh` runs, Then it exits non-zero (TDD red step).
   Check: `printf '#!/bin/sh\necho "hello, world"\n' > /tmp/old.sh && sed 's#\./hello\.sh#/tmp/old.sh#' test.sh > /tmp/t.sh && sh /tmp/t.sh; echo rc=$?` prints `rc=1`.
