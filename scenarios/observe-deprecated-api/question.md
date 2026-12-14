# Migrate a manifest off removed APIs

`/opt/course/observe-deprecated-api/legacy.yaml` was written for an old cluster and
is rejected by the current one.

1. Update the file **in place** so that every object uses an API version served by
   this cluster (adapt the fields where the schema changed). Keep the object names.
2. Apply it to namespace `api-ns`.

`kubectl apply -f` of the file must succeed, and Deployment `legacy-web` must be available.
