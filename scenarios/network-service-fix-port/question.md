# Service reaches the wrong pods

In namespace `network-service-fix-port` the Service `orders` should load-balance port `80`
across the pods of Deployment `orders` only. Two problems were reported:

- requests to `http://orders.network-service-fix-port` fail or time out,
- some requests end up on the pods of Deployment `payments`.

Fix the **Service** `orders` (do **not** change the Deployments or pod labels) so that:

- it still listens on port `80` (TCP),
- its endpoints are exactly the IPs of the `orders` pods, on the port the `orders`
  containers really listen on,
- every request to `http://orders.network-service-fix-port` returns the text `orders-v1`.
