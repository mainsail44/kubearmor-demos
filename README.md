# KubeArmor Demos for Starlight Containers and VMs

Practical KubeArmor demo material for Starlight / edge / regulated-infrastructure conversations.

This repo is intentionally **not Kubernetes-focused**. It is for Starlight-hosted Linux containers and Linux VMs / bare-metal hosts, using KubeArmor's VM/Bare-Metal mode where KubeArmor runs as a systemd service and policies are managed with `karmor vm policy`.

KubeArmor is a CNCF Sandbox runtime security enforcement engine. It restricts process execution, file access, and networking behavior for containers and nodes/VMs by using Linux Security Modules such as AppArmor, SELinux, or BPF-LSM, plus eBPF-based telemetry.

## Source links reviewed

- KubeArmor site: https://kubearmor.io/
- KubeArmor VM/Bare-Metal docs: https://docs.kubearmor.io/kubearmor/quick-links/kubearmor_vm
- KubeArmor upstream repo: https://github.com/kubearmor/KubeArmor
- AccuKnox demo page supplied by user: https://accuknox.com/videos/kubearmor-working-demo

## Demo goals

1. Show runtime enforcement for a Starlight/Podman container without Kubernetes.
2. Show runtime enforcement for a Linux VM or bare-metal host with `KubeArmorHostPolicy`.
3. Keep Windows status carefully scoped: upstream Windows support is in progress, not a verified finished VM agent in public KubeArmor.

## Demo 1: Starlight container runtime enforcement

This demo runs a disposable container on a Starlight host. The container includes a unique demo binary at `/demo/blocked-tool`. A KubeArmor host policy blocks that path. The test then tries to execute the binary inside the running container.

Files:

- `containers/app/Containerfile`
- `containers/policies/block-container-demo-tool-hostpolicy.yaml`
- `scripts/deploy-starlight-container-demo.sh`
- `scripts/test-starlight-container-policy.sh`

Why this demo is useful:

- It does not require Kubernetes.
- It maps to how Starlight runs containers on edge nodes.
- It proves runtime enforcement after a container is already running.
- It uses a unique `/demo/blocked-tool` path so the first policy does not block normal host tools like `bash`, `sleep`, `apt`, or `systemctl`.

Expected live story:

```bash
# On the Starlight host after KubeArmor VM/Bare-Metal mode is installed:
./scripts/deploy-starlight-container-demo.sh
karmor vm policy add containers/policies/block-container-demo-tool-hostpolicy.yaml
./scripts/test-starlight-container-policy.sh
karmor logs --gRPC=:32767 --json
```

Expected result:

- `/demo/allowed-tool` executes successfully inside the container.
- `/demo/blocked-tool` is denied by KubeArmor.
- `karmor logs` shows a policy match for `hsp-block-starlight-container-demo-tool`.

Customer-facing explanation:

> This container is already running on the Starlight node. KubeArmor applies a runtime policy from outside the container. When a process inside the container tries to execute a forbidden path, the kernel-level enforcement blocks it and emits an alert.

## Demo 2: Linux VM / bare-metal host enforcement

This demo targets a Linux VM or bare-metal Starlight node. It creates a harmless demo executable at `/opt/kubearmor-demo/blocked-vm-tool`, applies a `KubeArmorHostPolicy`, and verifies that execution is denied.

Files:

- `vm/policies/block-vm-demo-tool-hostpolicy.yaml`
- `scripts/setup-vm-demo-tool.sh`
- `scripts/test-vm-host-policy.sh`
- `scripts/install-kubearmor-vm-linux.sh`

Expected live story:

```bash
# On the Linux VM / Starlight host after KubeArmor VM/Bare-Metal mode is installed:
sudo ./scripts/setup-vm-demo-tool.sh
karmor vm policy add vm/policies/block-vm-demo-tool-hostpolicy.yaml
./scripts/test-vm-host-policy.sh
karmor logs --gRPC=:32767 --json
```

Expected result:

- `/opt/kubearmor-demo/allowed-vm-tool` executes successfully.
- `/opt/kubearmor-demo/blocked-vm-tool` is denied by KubeArmor.
- `karmor logs` shows a `MatchedHostPolicy` alert for `hsp-block-vm-demo-tool`.

Customer-facing explanation:

> This is the same runtime enforcement model, but for a Linux VM or host process instead of a container. It demonstrates that Starlight-managed nodes/VMs can get policy-based process controls without Kubernetes.

## CaraSoft Lab02 test status

Live Lab02 testing verified the Linux VM/host policy path with real KubeArmor enforcement and `MatchedHostPolicy` logs. Standalone Podman container-internal enforcement did not verify: KubeArmor accepted the policies, but the tested blocked path inside the container still executed and no container alert was emitted.

See: `docs/lab02-test-results.md`.

## Windows VM-agent status

Short version: upstream Windows support is in progress, not generally available as a finished KubeArmor VM agent.

See: `docs/windows-vm-agent-status.md`.

## Repository layout

```text
containers/app/                         Disposable container image for the non-Kubernetes container demo
containers/policies/                    KubeArmorHostPolicy for the Starlight container demo
vm/policies/                            KubeArmorHostPolicy for Linux VM/Bare-Metal demo
docs/windows-vm-agent-status.md         Current researched Windows status
scripts/                                Thin helper scripts for install/test flows
.github/workflows/verify.yml            Static verification for demo assets
```

## What this repo should not claim

- Do not describe these as Kubernetes demos.
- Do not claim Windows enforcement parity is available until upstream closes/ships the Windows support work.
- Do not claim KubeArmor works without compatible Linux kernel/LSM support.
- Do not claim policy enforcement from telemetry-only output; verify denied process/file/network behavior live.
