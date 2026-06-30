#!/usr/bin/env bash
set -euo pipefail

install -d -m 0755 /opt/kubearmor-demo
cat > /opt/kubearmor-demo/allowed-vm-tool <<'TOOL'
#!/bin/sh
echo allowed VM tool executed
TOOL
cat > /opt/kubearmor-demo/blocked-vm-tool <<'TOOL'
#!/bin/sh
echo blocked VM tool should not execute if KubeArmor policy is active
TOOL
chmod 0755 /opt/kubearmor-demo/allowed-vm-tool /opt/kubearmor-demo/blocked-vm-tool
ls -l /opt/kubearmor-demo
