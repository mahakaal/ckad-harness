# Change a ConfigMap and roll it out

In namespace `config-configmap-update`, Deployment `web` (2 replicas) reads ConfigMap
`web-config`: key `color` is injected as environment variable `COLOR`, and the whole
ConfigMap is mounted as files under `/etc/web`.

1. Change the value of key `color` in ConfigMap `web-config` from `blue` to `green`.
   Keep the other keys unchanged.
2. Make sure **all running pods** of `web` use the new value, both in the environment
   variable `COLOR` and in the file `/etc/web/color`. Do not change the Deployment's pod
   template other than what a rollout restart does; keep 2 replicas.
3. Create a new **immutable** ConfigMap named `web-release` in the same namespace with the
   single key `version` = `2.4.0`.
