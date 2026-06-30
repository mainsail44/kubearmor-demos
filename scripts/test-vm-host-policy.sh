#!/usr/bin/env bash
set -euo pipefail

/opt/kubearmor-demo/allowed-vm-tool

echo "Blocked VM command attempt. If KubeArmor policy is active, this should fail with permission denied."
set +e
/opt/kubearmor-demo/blocked-vm-tool
rc=$?
set -e

echo "blocked command exit code: $rc"
if [ "$rc" -eq 0 ]; then
  echo "WARNING: blocked VM tool executed successfully. KubeArmor policy may not be loaded/enforcing yet." >&2
  exit 2
fi

echo "KubeArmor enforcement observed for VM/host demo. Check alerts with: karmor logs --gRPC=:32767 --json"
