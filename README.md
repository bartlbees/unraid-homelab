# Unraid Homelab

Self-hosted infrastructure, Linux, Docker, networking, and cybersecurity homelab.

## Project overview

This repository documents my hands-on infrastructure projects, architectural decisions, troubleshooting, performance measurements, and migration procedures. The dedicated Unraid server and gaming desktop have been physically consolidated into a single host. Existing media and network services have been restored; final reliability and dedicated Radeon gaming validation remain in progress.

## Current capabilities

- Unraid storage, parity management, and backup procedures
- Docker container deployment and persistent storage
- Plex hardware-accelerated transcoding
- Steam Headless, Sunshine, and Moonlight remote gaming
- Tailscale remote connectivity and Pi-hole DNS filtering
- Infrastructure monitoring with Beszel
- Identity-based remote application access with Cloudflare Access

## Hardware architecture

| Component | Previous | Current |
| --- | --- | --- |
| CPU | AMD FX-8350 | Ryzen 7 5700G |
| RAM | 16 GB DDR3 | 32 GB DDR4 |
| Motherboard | AM3+ | ASUS TUF Gaming X570-Plus (Wi-Fi) |
| Gaming GPU | Quadro P2200 (proof of concept) | Radeon RX 6700 XT (installed; gaming validation pending) |
| Plex GPU | Shared Quadro P2200 | Dedicated Quadro P2200 (transcoding verified) |

## Lab journal

| Date | Project | Status |
| --- | --- | --- |
| Through December 5, 2026 | [Infrastructure history and retrospective](lab-journal/pre-2026-12-06-retrospective.md) | Historical milestones documented |
| December 6, 2026 | [Steam Headless deployment and consolidation preparation](lab-journal/2026-12-06.md) | Proof of concept successful |
| December 7, 2026 | [Backup integrity, security assessment and Zero Trust access](lab-journal/2026-12-07.md) | Initial remediation validated; assessment ongoing |
| December 8, 2026 | [Hardware consolidation: migration planning and risk review](lab-journal/2026-12-08.md) | Planning recorded; readiness checks pending |
| December 9, 2026 | [Migration readiness: storage, configuration and network continuity](lab-journal/2026-12-09.md) | Pre-migration checks recorded; recovery and hardware validation pending |
| December 13, 2026 | [Hardware consolidation and production service recovery](lab-journal/2026-12-13.md) · [Migration runbook](runbooks/2026-12-13-unraid-migration.pdf) | Hardware migrated; core services restored; final validation pending |

## Roadmap

- [x] Validate storage health and existing parity status
- [x] Deploy Steam Headless with persistent game storage
- [x] Verify local hardware-accelerated streaming alongside Plex
- [x] Validate refreshed backup archives and SHA-256 checksums
- [x] Implement and test identity-based access for an externally published application
- [x] Secure an off-server backup and prepare migration runbook
- [ ] Complete security assessment and prioritize remaining remediation
- [x] Complete physical hardware consolidation and restore existing core services
- [ ] Configure UPS protection and validate a clean production reboot
- [ ] Validate separate Radeon gaming and NVIDIA Plex workloads
- [ ] Benchmark gaming performance and evaluate remote streaming
- [ ] Develop network segmentation and an isolated Active Directory lab

## Skills developed

Linux administration, containerization, GPU acceleration, network troubleshooting, infrastructure monitoring, disaster recovery, capacity planning, identity and access management, security assessment, and change management.

## Documentation policy

Reports distinguish measured results from planned work and unverified assumptions. Credentials, private network addresses, hardware serial numbers, and other sensitive identifiers are omitted from public documentation.
