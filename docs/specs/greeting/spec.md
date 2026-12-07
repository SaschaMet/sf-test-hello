# Spec: friendly greeting in hello.sh

## Goal
`hello.sh` prints a friendly greeting instead of `hello, world`, and `test.sh` checks for that greeting.

The exact greeting wording is NOT part of this spec. It is decided at implement time:
the implementer asks the user for the exact greeting wording before changing any file,
and uses the answer verbatim (same characters, case, punctuation and spacing).
Below, `<GREETING>` stands for that user-given text, exactly as the user typed it.

TDD order: update the expected text in `test.sh` first (test fails), then change `hello.sh` (test passes).

## Current state
- `hello.sh:2` — `echo "hello, world"`.
- `test.sh:4` — `[ "$(sh ./hello.sh)" = "hello, world" ] || { echo "hello.sh printed the wrong text" >&2; exit 1; }`.
- Check command of the run: `sh ./test.sh`.
- The container's `sh` is dash. Its `echo` turns backslash sequences (`\t`, `\n`, ...) into control characters even inside single quotes, so `echo` cannot print every greeting unaltered.

## Quoting rule (both files)
Write `<GREETING>` into each file as one single-quoted shell word, called `<Q>` below:
- wrap the text in single quotes `'...'`;
- replace every `'` inside the text with `'\''`;
- leave every other character (`$`, backquote, `\`, `"`, `!`, spaces) as it is.

Example: the text `Say "hi", it's me` becomes `'Say "hi", it'\''s me'`.
Inside single quotes sh expands nothing, so `<Q>` evaluates to exactly `<GREETING>`.

## Modify list
0. Before any file change: ask the user for the exact greeting wording. Record the answer verbatim in the implement report.
   If the answer is exactly `hello, world` (the current output), change no file and report `question`: that answer is no change, so the Goal and the TDD red step (AC5) cannot hold. Options to offer: give a different greeting, or cancel the task.
1. `test.sh` — line 4: replace the expected string `"hello, world"` with `<Q>`. Nothing else on the line changes.
   Check: `sh ./test.sh` exits non-zero before step 2.
2. `hello.sh` — line 2: replace the line with `printf '%s\n' <Q>`. Do not use `echo` (see Current state: dash `echo` alters backslashes).
   Check: `sh ./test.sh` exits 0.

## Constraints
- POSIX sh only.
- No new files (this spec is the only new file, added by the planner).
- The implementer must not invent, shorten, translate or "improve" the wording.

## Out of scope
- Everything else in the repo, including `TASK.md`, `docs/specs/hello-world/` and `.factory/`.
- The comment on `test.sh:2` and the error message on `test.sh:4` stay as they are.

## How the checks hold the greeting
The checks never paste `<GREETING>` into quotes. They load it into the variable `G` with a quoted heredoc, which keeps every character literal (`$`, backquote, `\`, `"`, `'`):

```sh
G=$(cat <<'GREETING_EOF'
<GREETING>
GREETING_EOF
)
```

Paste the user's text unchanged in place of `<GREETING>`. `$(...)` strips trailing newlines here and in `test.sh` alike, so both sides compare the same way. Below, `<LOAD_G>` means this block.

## Acceptance criteria
All checks except AC3 and AC6 run in the container, whose working directory `/workspace` is the worktree root: `docker exec <container> sh -lc '<check>'`.

1. Given the user-given `<GREETING>`, When `sh ./hello.sh` runs, Then it prints exactly `<GREETING>`.
   Check: `<LOAD_G>; [ "$(sh ./hello.sh)" = "$G" ] && echo OK` prints `OK`.
2. Given both changes, When `sh ./test.sh` runs, Then it exits 0.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
   Together with AC1 this proves the expected string in `test.sh` equals `<GREETING>`: `test.sh` passes only if its expected value equals the output of `hello.sh`.
3. Given the implementation commit, When diffed against the spec commit, Then only `hello.sh` and `test.sh` changed.
   Check: `git diff --name-only <spec-commit>..HEAD` lists exactly `hello.sh` and `test.sh` (run on the host; git is not run in the container).
4. Given the new `hello.sh`, When its line 2 is read, Then it is a `printf '%s\n'` command with the single-quoted greeting, not an `echo` command.
   Check: `sed -n 2p hello.sh | grep -c -F "printf '%s\n' '"` prints `1`.
   (No grep for the substring `echo`: the greeting text itself may contain it, e.g. `Hecho! Hello`.)
5. Given a `<GREETING>` other than `hello, world` (step 0 guarantees it) and the test change alone, When `sh ./test.sh` runs against the old `hello.sh`, Then it exits non-zero (TDD red step).
   Check: run `sh ./test.sh; echo rc=$?` after step 1 and before step 2; expect `rc=1`.
6. Given the implement report, When it is read, Then it records the user's answer to the wording question verbatim, and that text is the one used in `<LOAD_G>` for AC1.
   Check: reviewer compares the report's recorded answer with the text used in AC1 (the report lives in the run folder on the host, outside the container).
