# Unix Swiss-Knife Admin Scripts

23 short, pragmatic scripts for Debian/Ubuntu daily administration: system health, package hygiene, network visibility, quick security checks, Kubernetes reporting, plus NFS/Samba status and kernel tuning suggestions.

## Banner in every script

For executable scripts, shebang stays line 1 and the custom banner is line 2:

`#Use with care - Made in Luxembourg - facundobarrera.me`

## New additions

- `21_nfs_status.sh`: NFS client/server status
- `22_samba_status.sh`: Samba client/server status
- `23_kernel_tuning_suggestions.sh`: advisory kernel/sysctl tuning guidance

## Quick start

```bash
cd unix-swissknife
chmod +x scripts/*.sh scripts/*.py scripts/*.pl scripts/lib/ui.sh upload_to_github.sh
```

## Example runs

```bash
./scripts/01_sys_uptime_load.sh
./scripts/21_nfs_status.sh
./scripts/22_samba_status.sh
./scripts/23_kernel_tuning_suggestions.sh
./scripts/20_quick_audit_bundle.sh
```

## Push to GitHub

```bash
./upload_to_github.sh "/Users/fbarre/Documents/New project/unix-swissknife" "git@github.com:<you>/<repo>.git"
```
