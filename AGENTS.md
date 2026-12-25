# ckad-harness — agent notes

CKAD exam simulator: a bash CLI (`ckad`) over a kind cluster (`ckad-sim`), a tmux
workspace and scenario bundles. Lives in a subfolder of `cka-harness` and shares no
code with it.

## Map
```
sim / sim.cmd        host launchers: bash (macOS/Linux), sim.cmd -> sim.ps1 (Windows); keep them in step
ckad                 CLI entry: command dispatch only
lib/core.sh          paths, state files, CKAD domains + weights, colours, helpers
lib/render.sh        Markdown -> terminal (wrap first, then style)
lib/scenario.sh      catalogue (task.json), prepare/grade/solve/cleanup, history, hints
lib/exam.sh          exam.json lifecycle: weighted pick, prepare-all, nav, flags, timer, report
lib/report.sh        one Markdown file per exam in $CKAD_REPORTS_DIR (host: reports/)
lib/cluster.sh       kind up/down, kubeconfig fix in container, image preload, metrics-server, doctor
lib/kit.sh           helpers for scenario scripts (COURSE, wait_*, probe, in_pod, node_exec)
lib/grade.sh         verify.sh assertions: check/expect/expect_match/check_sh, jp, can_i, finish
ui/workspace.sh      tmux layout + key bindings
ui/panel.sh          left pane, redraws the question on state change (no input)
ui/status.sh         status-right (one jq call, every second)
ui/menu.sh popup.sh  Ctrl-b m menu and popups
docker/              Dockerfile (amd64/arm64), entrypoint, bashrc, vimrc
scenarios/<id>/      task.json question.md solve.sh verify.sh [setup.sh] [cleanup.sh]
tests/               offline tests (tests/run.sh); live: `ckad validate`
```

## Rules
- State: `$CKAD_STATE_DIR` (default /var/lib/ckad): exam.json, practice.json,
  history.jsonl, exams.jsonl, hints.json, logs/. Writes go through `json_update`.
- Scenarios (78, 2–3 variants per `topic`): see docs/SCENARIOS.md, including its
  pitfalls list. Namespaces start with the id; points sum to 100; verify checks
  final state only; validate on the cluster with `ckad validate --jobs 4 <ids>`. Run `bash tests/run.sh` after any change.
- Bash >= 4 and GNU coreutils: run inside the container (`./sim shell`).
- Line endings: `.gitattributes` forces LF (CRLF only for .cmd/.ps1); the Dockerfile also strips CRs.
- Develop without rebuilding: `docker compose run --rm -v "$PWD:/opt/ckad" ckad shell`.
