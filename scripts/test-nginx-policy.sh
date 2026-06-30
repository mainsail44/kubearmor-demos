#!/usr/bin/env bash
set -euo pipefail

pod="$(kubectl get pod -l app=kubearmor-demo-nginx -o jsonpath='{.items[0].metadata.name}')"
echo "Using pod: $pod"

echo "Attempting apt execution; with policy loaded this should be blocked by KubeArmor."
set +e
kubectl exec "$pod" -- bash -lc 'apt update'
rc=$?
set -e
echo "kubectl exec exit code: $rc"

echo "Recent KubeArmor logs/alerts can be viewed with:"
echo "  karmor logs --json"
