#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

SC='.spec.template.spec.initContainers[?(@.name=="log-forwarder")]'
expect 20 "log-forwarder is an init container" "busybox:1.36" jp sidecar-ns deploy/orders "$SC.image"
expect 25 "log-forwarder has restartPolicy Always" Always jp sidecar-ns deploy/orders "$SC.restartPolicy"
expect 15 "logs volume mounted at /var/log/orders" "logs:/var/log/orders" jp sidecar-ns deploy/orders "$SC.volumeMounts[0].name}:{$SC.volumeMounts[0].mountPath"
expect 10 "app container unchanged" "app" jp sidecar-ns deploy/orders '.spec.template.spec.containers[*].name'
expect 10 "Deployment is available" 1 jp sidecar-ns deploy/orders .status.availableReplicas
check_sh 20 "kubectl logs shows the orders" "pod=\$(kubectl -n sidecar-ns get pods -l app=orders -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null) | select([.spec.initContainers[]?.name] | index(\"log-forwarder\"))][0].metadata.name // empty'); [ -n \"\$pod\" ] && kubectl -n sidecar-ns logs \"\$pod\" -c log-forwarder --tail=20 | grep -q 'order #'"

finish
