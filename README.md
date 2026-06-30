# KubeArmor Demos

Practical KubeArmor demo material for Starlight / edge / regulated-infrastructure conversations.

KubeArmor is a CNCF Sandbox runtime security enforcement engine. It restricts process execution, file access, and networking behavior for pods, containers, and nodes/VMs by using Linux Security Modules such as AppArmor, SELinux, or BPF-LSM, plus eBPF-based telemetry.

This repo is intentionally scoped as demo/runbook content. It does not vendor KubeArmor itself.

## Source links reviewed

- KubeArmor site: https://kubearmor.io/
- KubeArmor docs: https://docs.kubearmor.io/kubearmor/quick-links/deployment_guide
- KubeArmor VM/Bare-Metal docs: https://docs.kubearmor.io/kubearmor/quick-links/kubearmor_vm
- KubeArmor upstream repo: https://github.com/kubearmor/KubeArmor
- AccuKnox demo page supplied by user: https://accuknox.com/videos/kubearmor-working-demo

## Demo goals

1. Show Kubernetes workload enforcement with `KubeArmorPolicy`.
2. Show node/VM enforcement with `KubeArmorHostPolicy` in VM/Bare-Metal mode.
3. Be precise about platform support: Linux is the enforcement path today; Windows support is an upstream work item, not something to demo as generally available yet.

## Demo 1: Kubernetes nginx package-manager block

This mirrors the common KubeArmor getting-started path: deploy nginx, apply a policy that blocks package-management binaries, then attempt to execute them inside the pod.

```bash
./scripts/install-kubearmor-k8s.sh
kubectl apply -f k8s/manifests/nginx.yaml
kubectl apply -f k8s/manifests/block-nginx-package-managers.yaml
./scripts/test-nginx-policy.sh
```

Expected story: before policy, a workload can attempt package management; after policy, KubeArmor blocks the process execution and emits an alert.

## Demo 2: Linux VM/Bare-Metal host policy

This follows KubeArmor's VM/Bare-Metal mode: KubeArmor runs as a systemd service on a Linux host, and `karmor vm policy add` applies host policies.

```bash
# Install KubeArmor release package/tarball per upstream docs first.
sudo systemctl status kubearmor
karmor vm policy add vm/policies/block-sleep-hostpolicy.yaml
karmor logs --gRPC=:32767 --json
sleep 1
```

Expected story: KubeArmor blocks `/usr/bin/sleep` according to `KubeArmorHostPolicy` and emits `MatchedHostPolicy` telemetry.

## Windows VM-agent status

Short version: upstream Windows support is in progress, not generally available as a finished KubeArmor VM agent.

See: `docs/windows-vm-agent-status.md`.

## Repository layout

```text
k8s/manifests/                         Kubernetes demo app and policy
docs/windows-vm-agent-status.md        Current researched Windows status
vm/policies/                           Linux VM/Bare-Metal KubeArmorHostPolicy examples
scripts/                               Thin helper scripts for install/test flows
.github/workflows/verify.yml           Static verification for demo assets
```

## What this repo should not claim

- Do not claim Windows enforcement parity is available until upstream closes/ships the Windows support work.
- Do not claim KubeArmor works without compatible Linux kernel/LSM support.
- Do not claim policy enforcement from telemetry-only output; verify denied process/file/network behavior live.
