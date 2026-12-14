# Writing a scenario

A scenario is a folder `scenarios/<id>/`, where the id starts with its domain
(`design-job-fix`). Variants of the same exam topic share `topic` in task.json:
an exam picks at most one variant per topic.

The folder holds:

| File | Required | Purpose |
|---|---|---|
| `task.json` | yes | metadata (below) |
| `question.md` | yes | the task as the candidate reads it (Markdown, `# Title` first) |
| `solve.sh` | yes | reference solution; also shown by `ckad solution`, so comment the steps |
| `verify.sh` | yes | grader built on `lib/grade.sh`; points sum to 100 |
| `setup.sh` | no | starting state, run after the namespaces exist |
| `cleanup.sh` | no | cluster-scoped leftovers only (CRDs, ClusterRoles, docker images) |

The harness itself deletes and recreates the namespaces listed in `task.json` and
the folder `/opt/course/<id>/` (`$COURSE` in scripts), so most scenarios need no
cleanup script.

## task.json

```json
{
  "id": "design-job",
  "title": "Job with completions and parallelism",
  "domain": "design",            // design | deploy | observe | config | network
  "topic": "job",                // variants share it; an exam picks one per topic
  "difficulty": "easy",          // easy | medium | hard  -> weight 4 | 6 | 8
  "weight": 4,
  "minutes": 5,
  "namespaces": ["batch-work"],  // unique across all scenarios
  "hints": ["first hint", "second hint"],
  "docs": ["https://kubernetes.io/docs/..."]
}
```

## Scripts

Every script starts with the kit, which defines `TASK_ID`, `COURSE`, `NODE_CP`,
`NODE_WORKER` and helpers (`wait_deploy`, `wait_pods`, `probe`, `probe_tcp`,
`in_pod`, `node_exec`):

```bash
#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
```

`verify.sh` uses the grading library instead:

```bash
#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
check        10 "Job exists"            kubectl -n batch-work get job checksum
expect       20 "completions is 4"  4   jp batch-work job/checksum .spec.completions
expect_match 20 "answers"  "Welcome"    probe svc-ns http://echo-svc:8080
check_sh     50 "pipeline"              'kubectl -n x get pods | grep -q Running'
finish
```

- `check` passes when the command exits 0; `expect` compares trimmed output and
  reports `expected 'X', got 'Y'`; `expect_match` uses an extended regex;
  `check_sh` runs a shell snippet (use it for pipes and `!`).
- `jp <ns|-> <kind/name> <jsonpath>` wraps `kubectl get -o jsonpath='{...}'`;
  combine fields with `'.a} {.b'`.
- Grade the **final state** only, never how it was reached.
- Write names that make sense to the candidate: they are shown in the report.

## Pitfalls (all found in validation)

- **Namespaces** start with the scenario id; cluster-scoped objects carry the id
  in their name and are removed by `cleanup.sh`.
- **No vacuous passes:** the "before" score should be 0–20. Gate invariant and
  negative checks on progress (`kubectl get sa bot >/dev/null && ! ...`); never
  `expect ... ""`; tie "available" checks to the change (`expect "nginx:1.27 3/3"`).
- **Rollouts:** skip pods with `deletionTimestamp`, pick pods explicitly instead
  of `kubectl logs deploy/x`, and let `solve.sh` wait until old pods are gone.
- **Reachability:** `probe` retries for a few seconds (new Services need a moment);
  "blocked" checks use `check N "..." probe_blocked ...`, which fails if the probe
  pod could not start. **Egress** policies reach new pods late: test them with
  `kubectl exec` from the long-running client pod, printing `rc=$?`.
- **NodePorts:** `docker exec $NODE_WORKER curl http://<InternalIP>:<port>`.
- **Endpoints:** read EndpointSlices (`-l kubernetes.io/service-name=x`).
- No ingress controller: grade Ingress by spec. NetworkPolicy is enforced.

## Validate

Inside the workspace:

```bash
ckad validate design-job      # setup -> grade < 100 -> solve -> grade = 100 -> setup again -> cleanup
ckad validate --all
bash tests/run.sh             # offline lint: files, JSON, syntax, points = 100, unique namespaces
```
