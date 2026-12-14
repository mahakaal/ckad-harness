# Allow ingress from a labelled namespace and pod

Namespace `network-netpol-namespace` runs pods labelled `app=api` (nginx, port 80) behind
Service `api`. Monitoring tools run in namespace `network-netpol-namespace-monitoring`;
namespace `network-netpol-namespace-dev` (label `team=dev`) is used by developers.

1. Label namespace `network-netpol-namespace-monitoring` with `team=monitoring`.
2. In namespace `network-netpol-namespace` create a NetworkPolicy named `api-allow-monitoring`
   that applies to the `app=api` pods, controls **only ingress**, and allows incoming traffic
   on **TCP port 80** only from:
   - pods labelled `role=scraper` **that run in** a namespace labelled `team=monitoring`
     (both conditions must hold for the same pod), **or**
   - the IP range `172.31.0.0/16` (an external scraper network).

All other incoming traffic to the `api` pods must be blocked, including traffic from pods
labelled `role=scraper` in other namespaces, from unlabelled pods in the monitoring
namespace, and from pods in `network-netpol-namespace` itself.
