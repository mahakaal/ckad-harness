# Fix the permissions of a ServiceAccount

In namespace `config-rbac-fix`, Deployment `reporter` runs with ServiceAccount
`reporter`. The application fails with `403 Forbidden` errors. The namespace already
contains Role `reporter-role` and RoleBinding `reporter-binding` meant for it.

Fix the **existing** Role and RoleBinding (do not create other Roles or RoleBindings, do not
rename or delete these two) so that ServiceAccount `reporter`:

- can `get`, `list` and `watch` **configmaps**
- can `get` **secrets**, but can **not** `list` secrets
- gets no other new permissions (for example it must not be able to `delete` configmaps)

The RoleBinding must bind **only** ServiceAccount `reporter`.
