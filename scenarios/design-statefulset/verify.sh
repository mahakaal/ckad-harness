#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-statefulset
expect 10 "Service web is headless with selector app=web" "None web" jp $NS svc/web '.spec.clusterIP} {.spec.selector.app'
expect 5 "Service port http 80 -> 80" "http 80 80" jp $NS svc/web '.spec.ports[0].name} {.spec.ports[0].port} {.spec.ports[0].targetPort'
expect 15 "StatefulSet: serviceName web, 2 replicas, nginx:1.27" "web 2 nginx nginx:1.27" jp $NS sts/web '.spec.serviceName} {.spec.replicas} {.spec.template.spec.containers[0].name} {.spec.template.spec.containers[0].image'
expect 15 "volumeClaimTemplate www: RWO, standard, 20Mi, at /usr/share/nginx/html" "www ReadWriteOnce standard 20Mi /usr/share/nginx/html" jp $NS sts/web '.spec.volumeClaimTemplates[0].metadata.name} {.spec.volumeClaimTemplates[0].spec.accessModes[0]} {.spec.volumeClaimTemplates[0].spec.storageClassName} {.spec.volumeClaimTemplates[0].spec.resources.requests.storage} {.spec.template.spec.containers[0].volumeMounts[0].mountPath'
expect 15 "Pods web-0 and web-1 are ready" "true true" bash -c "kubectl -n $NS get pod web-0 -o jsonpath='{.status.containerStatuses[0].ready} ' && kubectl -n $NS get pod web-1 -o jsonpath='{.status.containerStatuses[0].ready}'"
expect 20 "PVCs www-web-0 and www-web-1 are Bound" "Bound Bound" bash -c "kubectl -n $NS get pvc www-web-0 -o jsonpath='{.status.phase} ' && kubectl -n $NS get pvc www-web-1 -o jsonpath='{.status.phase}'"
check_sh 20 "web-0.web and web-1.web resolve to the pod IPs" "
  for p in web-0 web-1; do
    ip=\$(kubectl -n $NS get pod \$p -o jsonpath='{.status.podIP}'); [ -n \"\$ip\" ] || { echo \"\$p has no IP\"; exit 1; }
    out=\$(in_pod $NS - nslookup \$p.web.$NS.svc.cluster.local) || { echo \"\$p.web does not resolve\"; exit 1; }
    printf '%s' \"\$out\" | grep -q \"Address: \$ip\" || { echo \"\$p.web does not resolve to \$ip\"; exit 1; }
  done"

finish
