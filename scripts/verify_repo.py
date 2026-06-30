#!/usr/bin/env python3
from pathlib import Path

required = [
    'README.md',
    'docs/windows-vm-agent-status.md',
    'docs/lab02-test-results.md',
    'containers/app/Containerfile',
    'containers/policies/block-container-demo-tool-hostpolicy.yaml',
    'vm/policies/block-vm-demo-tool-hostpolicy.yaml',
    'scripts/deploy-starlight-container-demo.sh',
    'scripts/test-starlight-container-policy.sh',
    'scripts/setup-vm-demo-tool.sh',
    'scripts/test-vm-host-policy.sh',
    'scripts/install-kubearmor-vm-linux.sh',
]
for name in required:
    p = Path(name)
    if not p.is_file() or p.stat().st_size == 0:
        raise SystemExit(f'missing or empty: {name}')

for old in [
    'k8s/manifests/nginx.yaml',
    'k8s/manifests/block-nginx-package-managers.yaml',
    'scripts/install-kubearmor-k8s.sh',
    'scripts/test-nginx-policy.sh',
]:
    if Path(old).exists():
        raise SystemExit(f'Kubernetes artifact should not be present: {old}')

checks = {
    'README.md': [
        'not Kubernetes-focused',
        'Starlight container runtime enforcement',
        'Linux VM / bare-metal host enforcement',
        'Do not describe these as Kubernetes demos',
    ],
    'containers/policies/block-container-demo-tool-hostpolicy.yaml': [
        'kind: KubeArmorHostPolicy',
        'hsp-block-starlight-container-demo-tool',
        '/demo/blocked-tool',
        'action: Block',
    ],
    'vm/policies/block-vm-demo-tool-hostpolicy.yaml': [
        'kind: KubeArmorHostPolicy',
        'hsp-block-vm-demo-tool',
        '/opt/kubearmor-demo/blocked-vm-tool',
        'action: Block',
    ],
    'docs/windows-vm-agent-status.md': [
        'Support Windows for KubeArmor',
        'open',
        'not generally available',
    ],
    'docs/lab02-test-results.md': [
        'VM_POLICY_VERIFIED',
        'CONTAINER_POLICY_NOT_VERIFIED',
        'MatchedHostPolicy',
        'hsp-block-uptime-demo',
    ],
}
for path, needles in checks.items():
    text = Path(path).read_text()
    missing = [needle for needle in needles if needle not in text]
    if missing:
        raise SystemExit(f'{path} missing {missing}')

readme = Path('README.md').read_text().lower()
for forbidden in ['kubectl apply', 'helm upgrade --install kubearmor-operator', 'nginx package-manager block']:
    if forbidden in readme:
        raise SystemExit(f'README still contains Kubernetes-focused phrase: {forbidden}')

print('static verification passed')
