# Migrate PDB, CronJob and HPA off removed APIs

`/opt/course/observe-deprecated-api-pdb/legacy.yaml` was written for an old cluster
and is rejected by the current one. It contains a Deployment, a PodDisruptionBudget,
a CronJob and a HorizontalPodAutoscaler.

1. Update the file **in place** so that every object uses an API version served by
   this cluster (adapt the fields where the schema changed). Keep the object names
   and all values (selectors, schedule, replicas, thresholds).
2. Apply it to namespace `observe-deprecated-api-pdb`.

`kubectl apply -f` of the file must succeed and Deployment `orders` must be available.
