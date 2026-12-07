# Spec: hello.sh prints `hello, world!`

## Goal
`hello.sh` prints `hello, world!` (with an exclamation mark) instead of `hello, world`.
TDD order: update the expected text in `test.sh` first (test fails), then change `hello.sh` (test passes).

## Current state
- `hello.sh:2` — `echo "hello, world"`.
- `test.sh:4` — `[ "$(sh ./hello.sh)" = "hello, world" ] || { ... exit 1; }`.

## Modify list
1. `test.sh` — change the expected string on line 4 from `"hello, world"` to `'hello, world!'`.
   Check: `sh ./test.sh` exits non-zero before step 2.
2. `hello.sh` — change line 2 to `echo 'hello, world!'`.
   Check: `sh ./test.sh` exits 0.

Single quotes keep `!` literal in every shell, including an interactive bash or zsh with history expansion on.

## Proposed diff
```diff
--- a/test.sh
+++ b/test.sh
@@ -1,4 +1,4 @@
 #!/bin/sh
 # Check for the fixture: hello.sh must print the greeting.
 set -eu
-[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
+[ "$(sh ./hello.sh)" = 'hello, world!' ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
--- a/hello.sh
+++ b/hello.sh
@@ -1,2 +1,2 @@
 #!/bin/sh
-echo "hello, world"
+echo 'hello, world!'
```

## Constraints
- POSIX sh only.
- No new files (this spec is the only new file, added by the planner).

## Out of scope
- Everything else in the repo, including `TASK.md`, `docs/specs/hello-world/` and `.factory/`.

## Acceptance criteria
Run checks 1, 2 and 4 in the container (`docker exec <container> sh -lc "<check>"`); run check 3 with git on the host in the worktree.

1. Given the changed `hello.sh`, When `sh ./hello.sh` runs, Then it prints exactly `hello, world!` and nothing else.
   Check: `test "$(sh ./hello.sh)" = 'hello, world!' && echo OK` prints `OK`.
2. Given both changes, When `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
3. Given the implementation commits, When diffed against the spec commit, Then only `hello.sh` and `test.sh` changed.
   Check: `git diff --name-only <spec-commit>..HEAD` lists exactly `hello.sh` and `test.sh`.
4. Given the new `test.sh` with the old `hello.sh`, When `sh ./test.sh` runs, Then it exits non-zero (TDD red step).
   Check: before editing `hello.sh`, `sh ./test.sh; echo rc=$?` prints `rc=1`.
