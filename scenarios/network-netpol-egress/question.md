# Restrict egress of a client pod

Namespace `network-netpol-egress` runs:

- Pod `client` (label `app=client`),
- pods labelled `app=db` (redis on TCP port `6379`) behind Service `db`,
- pods labelled `app=web` (nginx on port `80`) behind Service `web`.

Create a NetworkPolicy named `client-egress` that applies to the pods labelled `app=client`
and controls **only egress** (`policyTypes: [Egress]`). The `app=client` pods may only:

1. connect to pods labelled `app=db` in the same namespace on **TCP port 6379**,
2. send DNS queries (**UDP and TCP port 53**) to the pods labelled `k8s-app=kube-dns` in
   namespace `kube-system`.

All other outgoing traffic from `client` must be blocked. `client` must still be able to reach
the database by its Service name (`db:6379`).
