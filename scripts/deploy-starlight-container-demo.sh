#!/usr/bin/env bash
set -euo pipefail

runtime="${CONTAINER_RUNTIME:-podman}"
name="${KUBEARMOR_DEMO_CONTAINER:-kubearmor-starlight-container-demo}"
image="${KUBEARMOR_DEMO_IMAGE:-localhost/kubearmor-starlight-container-demo:latest}"

if ! command -v "$runtime" >/dev/null 2>&1; then
  echo "$runtime is required. Set CONTAINER_RUNTIME=docker if needed." >&2
  exit 1
fi

cd "$(dirname "$0")/.."
"$runtime" build -t "$image" -f containers/app/Containerfile containers/app
"$runtime" rm -f "$name" >/dev/null 2>&1 || true
"$runtime" run -d --name "$name" --label kubearmor.demo=starlight-container "$image" >/dev/null
"$runtime" ps --filter "name=$name"
echo "Container demo is running: $name"
echo "Next: karmor vm policy add containers/policies/block-container-demo-tool-hostpolicy.yaml"
