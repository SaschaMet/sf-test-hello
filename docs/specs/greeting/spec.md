# Spec: friendly greeting in hello.sh

## Goal
`hello.sh` prints a friendly greeting instead of `hello, world`, and `test.sh` expects that greeting so the check `sh ./test.sh` passes.

The exact greeting wording is NOT decided in this spec. It is decided at implement time:
the implementer asks the user for the exact greeting wording before changing any file, and uses the answer verbatim
(same characters, case, punctuation and spacing; no added or removed text).
Planning, grill and refine must not pick or suggest a wording.

A valid answer must meet both rules, because the check compares one line of output:
- It is a single line (no newline inside it). The script prints it followed by one newline.
- It is not exactly `hello, world` (the task asks for a change, and the TDD red step needs a different expected string).

If the answer breaks either rule, the implementer changes no file and asks again (outcome `question`), naming the rule it broke.

Below, `<GREETING>` stands for that user-given wording.

## Current state
- `hello.sh:2` — `echo "hello, world"`.
- `test.sh:4` — `[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }`.
- Check command of the run (`run.json` `workflow.checks`): `sh ./test.sh`.

## Implementation order
1. Ask the user for the exact greeting wording (outcome `question`). Change no file before the answer arrives.
   If the answer contains a newline or is exactly `hello, world`, ask again (see Goal); change no file.
2. Record the answer verbatim in the decision trail `<run>/decisions.md` (an entry whose `Decision:` line holds the wording).
3. TDD red: in `test.sh`, line 4, replace the expected string `"hello, world"` with `"<GREETING>"`.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=1` (old `hello.sh` still prints `hello, world`).
4. TDD green: in `hello.sh`, line 2, replace `hello, world` with `<GREETING>`.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.

## Modify list
1. `hello.sh` — line 2 prints `<GREETING>` (POSIX `echo` or `printf '%s\n'`; pick the form that prints the wording exactly, e.g. `printf` if the wording contains a backslash or starts with `-`).
2. `test.sh` — line 4 compares against `<GREETING>`. Keep the rest of the line (error message, `exit 1`) and lines 1-3 unchanged.

## Proposed diff (shape only; `<GREETING>` is filled in at implement time)
```diff
--- a/test.sh
+++ b/test.sh
@@ -1,4 +1,4 @@
 #!/bin/sh
 # Check for the fixture: hello.sh must print the greeting.
 set -eu
-[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
+[ "$(sh ./hello.sh)" = "<GREETING>" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }
--- a/hello.sh
+++ b/hello.sh
@@ -1,2 +1,2 @@
 #!/bin/sh
-echo "hello, world"
+echo "<GREETING>"
```
Quote the wording for sh so it survives verbatim (escape `"`, `$`, `` ` `` and `\` inside double quotes, or use single quotes).

## Constraints
- POSIX sh only. No new dependencies.
- No new files in the worktree (this spec is the only new file, added by the planner). The decision trail lives in the run folder, not the worktree.

## Out of scope
- Every other file: `TASK.md`, `.factory/`, `docs/specs/hello-world/`, this spec.
- Changing what the check command does beyond the expected string on `test.sh` line 4.
- Choosing, improving or translating the wording.

## Acceptance criteria
All checks run in the container from the worktree root.

1. Given the wording question, When the implementer starts, Then it asks the user for the exact greeting before any file changes, and `<run>/decisions.md` holds the answer verbatim.
   Check (host): `grep -F -- "<GREETING>" <run>/decisions.md | grep -F 'Decision:'` finds a line (the greeting is single-line, so one `Decision:` line holds it); the implement report shows the question was asked before the first commit.
2. Given the changed `hello.sh`, When `sh ./hello.sh` runs, Then it prints exactly `<GREETING>` followed by one newline and nothing else.
   Check: `[ "$(sh ./hello.sh)" = "<GREETING>" ] && [ "$(sh ./hello.sh | wc -l)" -eq 1 ] && echo OK` prints `OK`.
3. Given the changed `hello.sh`, When `sh ./hello.sh` runs, Then the output differs from the old text.
   Check: `[ "$(sh ./hello.sh)" != "hello, world" ] && echo OK` prints `OK`. No exception: an answer of exactly `hello, world` is re-asked (see Goal).
4. Given both changes, When the run check `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
5. Given `test.sh`, When a different `hello.sh` output is compared, Then the test fails (the test still guards the wording).
   Check: `sed 's/^echo .*/echo wrong/; s/^printf .*/echo wrong/' hello.sh > /tmp/h.sh && sed 's#sh ./hello.sh#sh /tmp/h.sh#' test.sh > /tmp/t.sh && sh /tmp/t.sh; echo rc=$?` prints `rc=1`.
6. Given the implementation branch, When diffed against the last spec commit, Then only `hello.sh` and `test.sh` changed.
   The base is the newest commit that touches `docs/specs/greeting/` (the branch may hold several spec commits; implement commits never touch the spec).
   Check (host, worktree): `git diff --name-only "$(git log -1 --format=%H -- docs/specs/greeting/)"..HEAD | sort` prints exactly the two lines `hello.sh` and `test.sh`.
7. Given both scripts, When syntax-checked, Then they parse.
   Check: `sh -n ./hello.sh && sh -n ./test.sh && echo OK` prints `OK`.
