#!/usr/bin/env python3
from pathlib import Path

required = [
    'README.md',
    'docs/windows-vm-agent-status.md',
    'k8s/manifests/nginx.yaml',
    'k8s/manifests/block-nginx-package-managers.yaml',
    'vm/policies/block-sleep-hostpolicy.yaml',
    'scripts/install-kubearmor-k8s.sh',
    'scripts/test-nginx-policy.sh',
    'scripts/install-kubearmor-vm-linux.sh',
]
for name in required:
    p = Path(name)
    if not p.is_file() or p.stat().st_size == 0:
        raise SystemExit(f'missing or empty: {name}')

checks = {
    'k8s/manifests/block-nginx-package-managers.yaml': ['kind: KubeArmorPolicy', 'action: Block', '/usr/bin/apt-get'],
    'vm/policies/block-sleep-hostpolicy.yaml': ['kind: KubeArmorHostPolicy', 'kubearmor.io/hostname', '/usr/bin/sleep'],
    'docs/windows-vm-agent-status.md': ['Support Windows for KubeArmor', 'open', 'not generally available'],
    'README.md': ['KubeArmor Demos', 'Windows VM-agent status', 'KubeArmorHostPolicy'],
}
for path, needles in checks.items():
    text = Path(path).read_text()
    missing = [needle for needle in needles if needle not in text]
    if missing:
        raise SystemExit(f'{path} missing {missing}')
print('static verification passed')
