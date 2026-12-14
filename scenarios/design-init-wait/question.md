# Pod stuck in Init waits for a Service

In namespace `design-init-wait` the Pod `api` never leaves the `Init` phase. Its init
containers wait for a Redis backend that runs as Pod `cache`, but nobody created the
Service they look for.

Find out from the init containers which Service name and port they wait for, then create
that Service:

- type `ClusterIP`, port `6379` -> targetPort `6379`
- selector **exactly** `app=cache` and `tier=backend` (there is another, legacy pod with
  label `app=cache` that must **not** receive traffic)

Do not modify or recreate Pod `api`. It must reach the `Running` state with its main
container ready.
