# Lock down a three-tier app

Namespace `netpol-ns` runs pods labelled `app=frontend`, `app=api` (nginx, port 80,
Service `api`) and `app=db` (redis, port 6379, Service `db`). Create:

1. NetworkPolicy `default-deny`: blocks **all incoming** traffic to every pod in the namespace.
2. NetworkPolicy `api-allow-frontend`: pods `app=api` accept traffic **only from**
   `app=frontend` pods, on TCP port **80**.
3. NetworkPolicy `db-allow-api`: pods `app=db` accept traffic **only from** `app=api`
   pods, on TCP port **6379**.
