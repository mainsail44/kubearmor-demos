#!/usr/bin/env bash
set -euo pipefail

VER="${1:-1.6.5}"
ARCH="${ARCH:-amd64}"

cat <<EOF
This helper prints the upstream Linux VM/Bare-Metal install commands.
Review the release version and run manually on the target Linux Starlight host/VM.

wget https://github.com/KubeArmor/KubeArmor/releases/download/v${VER}/kubearmor_${VER}_linux-${ARCH}.deb
sudo apt --no-install-recommends install ./kubearmor_${VER}_linux-${ARCH}.deb
sudo systemctl daemon-reload
sudo systemctl start kubearmor
sudo systemctl status kubearmor

Container demo policy:
karmor vm policy add containers/policies/block-container-demo-tool-hostpolicy.yaml

VM/host demo policy:
karmor vm policy add vm/policies/block-vm-demo-tool-hostpolicy.yaml

Alerts:
karmor logs --gRPC=:32767 --json
EOF
