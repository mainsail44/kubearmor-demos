#!/usr/bin/env bash
set -euo pipefail

runtime="${CONTAINER_RUNTIME:-podman}"
name="${KUBEARMOR_DEMO_CONTAINER:-kubearmor-starlight-container-demo}"

if ! command -v "$runtime" >/dev/null 2>&1; then
  echo "$runtime is required. Set CONTAINER_RUNTIME=docker if needed." >&2
  exit 1
fi

"$runtime" inspect "$name" >/dev/null

echo "Allowed control command:"
"$runtime" exec "$name" /demo/allowed-tool

echo "Blocked command attempt. If KubeArmor policy is active, this should fail with permission denied."
set +e
"$runtime" exec "$name" /demo/blocked-tool
rc=$?
set -e

echo "blocked command exit code: $rc"
if [ "$rc" -eq 0 ]; then
  echo "WARNING: blocked tool executed successfully. KubeArmor policy may not be loaded/enforcing yet." >&2
  exit 2
fi

echo "KubeArmor enforcement observed for container demo. Check alerts with: karmor logs --gRPC=:32767 --json"
