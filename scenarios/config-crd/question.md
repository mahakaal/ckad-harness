# Use a CustomResourceDefinition

An operator installed the CRD `backups.data.ckad.io` (kind `Backup`).

In namespace `crd-ns`:

1. Create a `Backup` named `nightly` with `spec.schedule: "0 2 * * *"` and
   `spec.retentionDays: 7`.
2. Delete the `Backup` named `obsolete`.
3. Write the **short name** of the `Backup` resource to `/opt/course/config-crd/shortname.txt`.
