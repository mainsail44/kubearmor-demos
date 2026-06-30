# KubeArmor Windows VM-agent status

Status checked: 2026-06-30

## Summary

KubeArmor's production-ready enforcement path is Linux-oriented. It uses Linux kernel security and observability mechanisms such as AppArmor, SELinux, BPF-LSM, and eBPF. KubeArmor documents support for pods, containers, and nodes/VMs, but the VM/Bare-Metal recipe is explicitly demonstrated for Ubuntu/Linux hosts via systemd.

Windows support is visible in upstream planning work, but it appears to be under development and not generally available as a finished Windows VM agent.

## Evidence reviewed

### Official KubeArmor positioning

KubeArmor describes itself as a runtime security enforcement system for pods, containers, and nodes/VMs. The KubeArmor README says it restricts process execution, file access, and networking operations at the system level and leverages Linux Security Modules such as AppArmor, SELinux, or BPF-LSM, with eBPF telemetry.

Source: https://github.com/kubearmor/KubeArmor

### Official VM/Bare-Metal deployment docs

The VM/Bare-Metal deployment page says the recipe explains how to use KubeArmor directly on a VM/Bare-Metal machine and that the documented/tested steps are on Ubuntu hosts. It installs KubeArmor as a systemd process and uses `karmor` to manage policies and show alerts/telemetry.

Source: https://docs.kubearmor.io/kubearmor/quick-links/kubearmor_vm

### Upstream Windows tracking issues / PRs

The upstream issue `Support Windows for KubeArmor` is open:

- https://github.com/kubearmor/KubeArmor/issues/2049

That issue states that KubeArmor currently uses eBPF and LSMs on Linux, while Windows requires a separate implementation. It tracks work for Windows observability and enforcement, including process callbacks, minifilter drivers, Windows Filtering Platform, and policy mapping.

A related Windows observability issue is also open:

- https://github.com/kubearmor/KubeArmor/issues/2167

A related refactor PR is open:

- https://github.com/kubearmor/KubeArmor/pull/2305

The PR states it is part of the Windows-support issue and is intended to refactor KubeArmor to support both Linux and Windows OS paths because kernel-space components are fundamentally different between the operating systems.

## Practical interpretation

For demos today:

- Linux Kubernetes workloads: appropriate for KubeArmor enforcement demos.
- Linux VM/Bare-Metal hosts: appropriate for KubeArmorHostPolicy demos.
- Windows VM agents: do not present as generally available unless a specific AccuKnox/KubeArmor build or private preview is provided and verified.

If a customer asks whether KubeArmor has Windows VM agents today, answer carefully:

> Upstream KubeArmor has active Windows-support work, but public upstream issues still track Windows observability and enforcement as open work. The documented VM/Bare-Metal KubeArmor path is Linux/Ubuntu/systemd based. We should validate any claimed Windows agent against a specific release artifact or vendor/private-preview build before treating it as supported.

## Demo implication

Build the KubeArmor demo around Linux enforcement first. For Windows, include a roadmap/status slide or stub, not a live enforcement claim, unless we obtain and verify a Windows-specific KubeArmor/AccuKnox agent package.
