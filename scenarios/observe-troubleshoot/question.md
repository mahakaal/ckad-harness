# Troubleshoot two Deployments

Neither Deployment in namespace `debug-ns` has any running pod.

- **`catalog`** should run the official image `nginx:1.27`.
- **`search`** must keep its CPU request but needs at most **`128Mi`** of memory
  (requests and limits); the current value cannot be satisfied by any node.

Fix both so that all their replicas are available.
