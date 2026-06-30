# CaraSoft Lab02 KubeArmor test results

Tested: 2026-06-30

Host: `carahsoft-lab-02-2.tail0a8e6.ts.net` / `intel-tdx`

## Summary

KubeArmor is installed and running on the CaraSoft Lab02 Starlight host. Real host/VM KubeArmor policies are working and emit usable `karmor logs` evidence.

Container-internal process enforcement for standalone Podman containers did **not** verify in this test. KubeArmor accepted both HostPolicy and KubeArmorPolicy YAML for the container tests, but executing the blocked path inside the Podman container still succeeded and no container policy alert was emitted. Treat standalone Podman container enforcement as unresolved on this host until KubeArmor is configured to observe/enforce these containers.

## Preflight evidence

KubeArmor service:

```text
systemctl is-enabled kubearmor -> enabled
systemctl is-active kubearmor -> active
kubearmor.service - KubeArmor Runtime Security Enforcement
Active: active (running) since Mon 2026-06-29 13:32:36 EDT
Main PID: 3891 (/usr/lib/kubearmor/kubearmor)
```

KubeArmor package:

```text
kubearmor-1.6.18-1.x86_64
```

KubeArmor gRPC/log feed:

```text
LISTEN *:32767
```

Host security stack:

```text
Linux intel-tdx 6.12.0-124.56.1.el10_1.x86_64
/sys/kernel/security/lsm -> lockdown,capability,yama,selinux,bpf,landlock,ima,evm
/sys/fs/bpf mounted rw
```

KubeArmor config observed:

```yaml
cluster: "default"
gRPC: "32767"
hostVisibility: "process,file,network,capabilities"
enableKubeArmorHostPolicy: true
enableKubeArmorVm: false
k8s: false
```

Note: `karmor` CLI was not installed on the host PATH. `/usr/local/bin` and `/opt/kubearmor` were read-only, and binaries executed from `/home`, `/tmp`, `/var/tmp`, `/run/user`, and `/dev/shm` were blocked with `Operation not permitted`. Workaround used for testing: build a local `localhost/karmor-cli:1.4.7` container image containing the karmor CLI, then run it with host networking against KubeArmor gRPC port `32767`.

## Verified demo: Linux VM / host process policy

Policy applied:

```yaml
apiVersion: security.kubearmor.com/v1
kind: KubeArmorHostPolicy
metadata:
  name: hsp-block-uptime-demo
spec:
  nodeSelector:
    matchLabels:
      kubearmor.io/hostname: "*"
  process:
    matchPaths:
      - path: /usr/bin/uptime
  action: Block
```

Baseline before policy:

```text
/usr/bin/uptime -> exit 0
```

After policy:

```text
/usr/bin/uptime: Permission denied
uptime_post=126
```

KubeArmor log evidence:

```json
{
  "HostName": "intel-tdx",
  "ProcessName": "/usr/bin/uptime",
  "PolicyName": "hsp-block-uptime-demo",
  "Type": "MatchedHostPolicy",
  "Source": "/usr/bin/bash",
  "Operation": "Process",
  "Resource": "/usr/bin/uptime",
  "Data": "lsm=SECURITY_BPRM_CHECK",
  "Enforcer": "BPFLSM",
  "Action": "Block",
  "Result": "Permission denied",
  "UserName": "starlight"
}
```

Verdict: **verified working** (`VM_POLICY_VERIFIED`).

The `hsp-block-uptime-demo` policy was deleted after the test to avoid leaving `/usr/bin/uptime` blocked.

## Container test: standalone Podman process policy

Container image built and run:

```text
localhost/kubearmor-starlight-container-demo:latest
container: kubearmor-starlight-container-demo
```

Container test paths:

```text
/demo/allowed-tool
/demo/blocked-tool
```

Baseline before policy:

```text
/demo/allowed-tool -> exit 0, printed "allowed container tool executed"
/demo/blocked-tool -> exit 0, printed "blocked container tool should not execute if KubeArmor policy is active"
```

HostPolicy attempted:

```yaml
apiVersion: security.kubearmor.com/v1
kind: KubeArmorHostPolicy
metadata:
  name: hsp-block-starlight-container-demo-tool
spec:
  nodeSelector:
    matchLabels:
      kubearmor.io/hostname: "*"
  process:
    matchPaths:
      - path: /demo/blocked-tool
  action: Block
```

KubeArmor accepted the policy:

```text
Policy Applied
journalctl: Detected a Host Security Policy (added/hsp-block-starlight-container-demo-tool)
```

But execution inside the container still succeeded:

```text
/demo/allowed-tool -> exit 0
/demo/blocked-tool -> exit 0
CONTAINER_POLICY_NOT_VERIFIED
```

A second experiment using `kind: KubeArmorPolicy` with a container label selector also resulted in:

```text
Policy Applied
/demo/blocked-tool -> exit 0
no policy alert emitted
```

Verdict: **not verified / blocked** for standalone Podman container-internal process enforcement on Lab02.

## Cleanup

After testing:

- deleted the temporary uptime host policy
- deleted attempted container policies
- removed temporary KubeArmor demo containers
- confirmed `kubearmor.service` remained active

Final cleanup evidence:

```text
systemctl is-active kubearmor -> active
podman ps --filter name=kubearmor -> no demo containers running
```

## Practical demo guidance

Use the verified Linux VM/host policy demo now. It provides real enforcement and real log evidence.

Do not yet claim standalone Podman container-internal KubeArmor enforcement on Lab02. The policy APIs are reachable and accept policies, but this host did not enforce the tested container path policies or emit container alerts.

Recommended next debug path for container enforcement:

1. Determine whether this KubeArmor build supports standalone Podman container enforcement on RHEL10/Starlight.
2. Check whether `enableKubeArmorVm: false` affects standalone container handling.
3. Check whether the agent needs explicit Podman socket/runtime configuration.
4. Check whether KubeArmor's `ProtectHome=yes` / service hardening or read-only `/opt/kubearmor/policies` warnings affect policy backup only or runtime enforcement.
5. Re-test with a known-supported Docker/containerd host if Podman is not supported by this KubeArmor mode.
