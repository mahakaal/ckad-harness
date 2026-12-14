# ServiceAccount and RBAC

In namespace `rbac-ns`:

1. Create ServiceAccount `deploy-bot`.
2. Create Role `deploy-manager` allowing `get`, `list`, `watch`, `update` and `patch`
   on **deployments** (API group `apps`), and nothing else.
3. Bind it to the ServiceAccount with RoleBinding `deploy-bot-binding`.
4. Make the existing Deployment `bot` run with ServiceAccount `deploy-bot`.

`deploy-bot` must **not** be able to delete deployments or read secrets.
