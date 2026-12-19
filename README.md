# Unraid Homelab

Self-hosted infrastructure, Linux, Docker, networking, and cybersecurity homelab.

## Project overview

This repository documents my hands-on infrastructure projects, architectural decisions, troubleshooting, performance measurements, and migration procedures. The dedicated Unraid server and gaming desktop have been physically consolidated into a single host. The RX 6700 XT now runs Steam Headless alongside Plex on the Quadro P2200. A local Portal 2 session demonstrated simultaneous GPU activity. I verified encrypted 1080p Plex Direct Play over cellular. Remote gaming latency and heavier games still need testing.

## Current capabilities

- Unraid storage, parity management, and backup procedures
- Docker container deployment and persistent storage
- Plex hardware-accelerated transcoding
- Steam Headless, Sunshine, and Moonlight remote gaming
- Tailscale remote connectivity and Pi-hole DNS filtering
- CAKE Smart Queue Management (SQM) for latency control under load
- Infrastructure monitoring with Beszel
- UPS monitoring over USB and email alerts for Unraid system events
- Identity-based remote application access with Cloudflare Access

## Hardware architecture

| Component | Previous | Current |
| --- | --- | --- |
| CPU | AMD FX-8350 | Ryzen 7 5700G |
| RAM | 16 GB DDR3 | 32 GB DDR4 |
| Motherboard | AM3+ | ASUS TUF Gaming X570-Plus (Wi-Fi) |
| Gaming GPU | Quadro P2200 (proof of concept) | Radeon RX 6700 XT (Portal 2 and Sunshine) |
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
| December 15, 2026 | [Reboot checks, VPN routing and Steam Headless migration](lab-journal/2026-12-15.md) | Core services recovered and Radeon encoders detected |
| December 16, 2026 | [Portal 2 and Plex benchmark and Radeon voltage test](lab-journal/2026-12-16.md) · [Session chart](lab-journal/assets/2026-12-16-gaming-plex.svg) · [Monitor](scripts/gaming-monitor.sh) | Concurrent GPU activity verified, stock voltage restored |
| December 17, 2026 | [Flint 2 migration and bufferbloat testing](lab-journal/2026-12-17.md) | Router replaced, bufferbloat grade improved from B to A+ |
| December 18, 2026 | [UPS monitoring and secure remote playback](lab-journal/2026-12-18.md) | Battery self-test passed, warning email received and 1080p Direct Play verified over cellular |

## Roadmap

- [x] Validate storage health and existing parity status
- [x] Deploy Steam Headless with persistent game storage
- [x] Verify local hardware-accelerated streaming alongside Plex
- [x] Validate refreshed backup archives and SHA-256 checksums
- [x] Implement and test identity-based access for an externally published application
- [x] Secure an off-server backup and prepare migration runbook
- [ ] Complete security assessment and prioritize remaining remediation
- [x] Complete physical hardware consolidation and restore existing core services
- [x] Verify storage, DNS and container recovery after a production reboot
- [x] Validate separate Radeon gaming and NVIDIA Plex workloads during local gameplay
- [x] Record a stock gaming and Plex performance baseline
- [x] Export the Unraid boot configuration after migration
- [ ] Confirm startup settings and verify updated off-server backups
- [ ] Test a heavier game and capture Moonlight latency and frame statistics locally and over Tailscale
- [ ] Repeat thermal measurements before deciding whether to keep a Radeon voltage offset
- [x] Install the Flint 2 and verify local service access
- [x] Compare loaded latency before and after enabling CAKE SQM
- [x] Back up the router configuration privately and retest remote access
- [x] Install the UPS, verify battery transfer and test email alerts with a simulated warning
- [x] Restrict Plex media access to read-only and verify encrypted remote Direct Play
- [ ] Test graceful UPS shutdown and recovery, then measure battery runtime separately
- [ ] Develop network segmentation and an isolated Active Directory lab

## Skills developed

Linux administration, containerization, GPU acceleration, network troubleshooting, infrastructure monitoring, disaster recovery, capacity planning, identity and access management, security assessment, and change management.

## Documentation policy

Reports distinguish measured results from planned work and unverified assumptions. Credentials, private network addresses, hardware serial numbers, and other sensitive identifiers are omitted from public documentation.
