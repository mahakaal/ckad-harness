#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

# bravo holds ~150Mi (alpha ~0Mi); alpha spins at ~250m CPU (bravo ~0m).
expect 50 "memory.txt names the pod using most memory" bravo bash -c "tr -d ' \n' < '$COURSE/memory.txt'"
expect 50 "cpu.txt names the pod using most CPU" alpha bash -c "tr -d ' \n' < '$COURSE/cpu.txt'"

finish
