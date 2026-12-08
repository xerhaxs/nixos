# docs

## Purpose

How-to pages for setting up and maintaining the hosts and services that are not tied to a single module folder. This folder becomes the maintenance wiki at the end of the rework (`TODO.md`, phase 28); until then it only holds the pages below.

## Contents

| File | Description |
|---|---|
| [`disaster-recovery.md`](disaster-recovery.md) | Data classes, backup copies, keys to keep offline, recovery per scenario, restore tests. |
| [`jellyfin.md`](jellyfin.md) | Jellyfin server settings, Live TV (German public broadcasters), Shield and desktop client settings for direct play with lossless audio, troubleshooting. |
| [`keepassxc-ssh-agent.md`](keepassxc-ssh-agent.md) | SSH keys in KeePassXC: setup. |
| [`mail-pgp-jmap.md`](mail-pgp-jmap.md) | OpenPGP with Stalwart (WKD, encryption at rest), GnuPG, Thunderbird, JMAP on the phone. |
| [`microphone.md`](microphone.md) | Rode Procaster on a Behringer UMC22: hardware setup and the EasyEffects chain. |
| [`offline-installation.md`](offline-installation.md) | Plan for the offline installer image and the local binary cache. |
| [`proton-drive.md`](proton-drive.md) | Proton Drive backup of NixOS-Server1: contents, schedule and versions, restore, emergency access without own devices. |
| [`rss.md`](rss.md) | Miniflux accounts, Fluent Reader on the clients, Read You on the phone. |
| [`service-settings.md`](service-settings.md) | Which settings of each server service live in NixOS and which in the service itself. |
| [`updates-and-vulnerabilities.md`](updates-and-vulnerabilities.md) | Where versions are pinned, how to update them, CVE scan and update status in Grafana. |
| [`vulnerability-review.md`](vulnerability-review.md) | How to review CVE candidates, candidates left open on purpose. |
| [`workarounds.md`](workarounds.md) | Own patches and overrides that wait for upstream, with how to tell they are obsolete. |
