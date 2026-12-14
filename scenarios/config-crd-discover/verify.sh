#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

G=config-crd-discover.ckad.io
expect 30 "resources.txt lists gadgets, gizmos, widgets" "gadgets gizmos widgets" bash -c "echo \$(sed 's/[[:space:]]*\$//; /^\$/d' '$COURSE/resources.txt')"
expect 35 "widgets.txt lists all 4 Widgets as namespace/name" "config-crd-discover-blue/delta config-crd-discover-green/gamma config-crd-discover-red/alpha config-crd-discover-red/beta" bash -c "echo \$(sed 's/[[:space:]]*\$//; /^\$/d' '$COURSE/widgets.txt')"
expect 25 "Widget gamma has spec.replicas 5" 5 jp config-crd-discover-green widgets.$G/gamma .spec.replicas
expect 10 "Widget gamma keeps spec.size medium" "5 medium" jp config-crd-discover-green widgets.$G/gamma '.spec.replicas} {.spec.size'

finish
