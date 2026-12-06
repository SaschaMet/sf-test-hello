# Spec: add a CI workflow that runs `test.sh`

## Goal
Add a GitHub Actions workflow that runs the repo's test (`sh ./test.sh`) on every push and every pull request.

## Current state
- No `.github/` directory exists.
- `test.sh` is the repo's only check (`.factory/setup.json`: `{ "commands": ["sh ./test.sh"] }`). It is POSIX sh and needs only `sh`.

## Modify list
1. `.github/workflows/test.yml` (new) — one workflow, one job `test` on `ubuntu-latest`:
   step 1 checks out the repo with `actions/checkout@v4`; step 2 (the last step) runs `sh ./test.sh`.

## Proposed file
```yaml
name: test

on:
  push:
  pull_request:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: sh ./test.sh
```

## Constraints
- TDD note: this change adds config, not code. The "red" check is acceptance criterion 1 failing before the file exists.
- No branch filters on the triggers: the task says "every push and pull request".

## Out of scope
- `hello.sh`, `test.sh`, `TASK.md`, `.factory/`, and every other existing file.
- Running the workflow on GitHub (needs a push; the factory never pushes).
- Matrix builds, caching, linters, badges.

## Acceptance criteria
All checks run in the container from the repo root. `npx --yes yaml@2` is the `yaml` npm package CLI (network access in the container is required).

1. Given the new file, When it is parsed as YAML, Then parsing succeeds.
   Check: `npx --yes yaml@2 valid < .github/workflows/test.yml; echo rc=$?` prints `rc=0`.
2. Given the parsed workflow, When its `on` key is read, Then it names both `push` and `pull_request`.
   Check: `npx --yes yaml@2 --json --single < .github/workflows/test.yml | node -e 'const w=JSON.parse(require("fs").readFileSync(0,"utf8"));const o=w.on;const k=Array.isArray(o)?o:typeof o==="string"?[o]:Object.keys(o||{});process.exit(k.includes("push")&&k.includes("pull_request")?0:1)'; echo rc=$?` prints `rc=0`.
3. Given the parsed workflow, When its jobs are read, Then there is exactly one job, it runs on `ubuntu-latest`, one step uses `actions/checkout`, and the last step's `run` is `sh ./test.sh`.
   Check: `npx --yes yaml@2 --json --single < .github/workflows/test.yml | node -e 'const w=JSON.parse(require("fs").readFileSync(0,"utf8"));const j=Object.values(w.jobs||{});const s=(j[0]||{}).steps||[];const ok=j.length===1&&j[0]["runs-on"]==="ubuntu-latest"&&s.some(x=>String(x.uses||"").startsWith("actions/checkout"))&&String((s[s.length-1]||{}).run||"").trim()==="sh ./test.sh";process.exit(ok?0:1)'; echo rc=$?` prints `rc=0`.
4. Given the repo, When the command the workflow runs is executed, Then it passes.
   Check: `sh ./test.sh; echo rc=$?` prints `rc=0`.
5. Given the implementation branch, When diffed against the spec commit, Then only the workflow file changed.
   Check: `git diff --name-only <spec-commit>..HEAD` (on the host) lists exactly `.github/workflows/test.yml`.
