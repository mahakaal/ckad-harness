# Run an agent on every node

In namespace `agents` create a **DaemonSet** `node-monitor`:

- pod label `app=node-monitor`
- container `monitor`, image `busybox:1.36`, command `sh -c "sleep infinity"`
- resource requests: `cpu: 10m`, `memory: 16Mi`
- it must run one pod on **every** node of the cluster, **including the control plane**

Do not remove the control-plane taint.
