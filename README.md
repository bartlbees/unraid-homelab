# Unraid Homelab

Self-hosted infrastructure, Linux, Docker, networking, and cybersecurity homelab.

## Project overview

This repository documents my hands-on infrastructure projects, architectural decisions, troubleshooting, performance measurements, and migration procedures. My current project is consolidating a dedicated Unraid server and gaming desktop into a single host while preserving existing media services.

## Current capabilities

- Unraid storage, parity management, and backup procedures
- Docker container deployment and persistent storage
- Plex hardware-accelerated transcoding
- Steam Headless, Sunshine, and Moonlight remote gaming
- Tailscale remote connectivity and Pi-hole DNS filtering
- Infrastructure monitoring with Beszel

## Hardware architecture

| Component | Current | Planned |
| --- | --- | --- |
| CPU | AMD FX-8350 | Ryzen 7 5700G |
| RAM | 16 GB | 32 GB DDR4 |
| Gaming GPU | Quadro P2200 | Radeon RX 6700 XT |
| Plex GPU | Shared Quadro P2200 | Dedicated Quadro P2200 |

## Lab journal

| Date | Project | Status |
| --- | --- | --- |
| December 6, 2026 | [Steam Headless deployment and consolidation preparation](lab-journal/2026-12-06.md) | Proof of concept successful |
| December 13, 2026 | Physical hardware consolidation and dedicated GPU configuration | Planned |

## Roadmap

- [x] Validate storage health and existing parity status
- [x] Deploy Steam Headless with persistent game storage
- [x] Verify local hardware-accelerated streaming alongside Plex
- [ ] Refresh backups and prepare migration runbook
- [ ] Complete hardware consolidation and validate separate GPU workloads
- [ ] Benchmark gaming performance and evaluate remote streaming
- [ ] Develop network segmentation and an isolated Active Directory lab

## Skills developed

Linux administration, containerization, GPU acceleration, network troubleshooting, infrastructure monitoring, disaster recovery, capacity planning, and change management.

## Documentation policy

Reports distinguish measured results from planned work and unverified assumptions. Credentials, private network addresses, hardware serial numbers, and other sensitive identifiers are omitted from public documentation.
