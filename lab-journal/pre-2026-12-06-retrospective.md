# Unraid Homelab — Infrastructure History and Retrospective

**Period:** Initial documented platform through December 5, 2026  
**Compiled:** December 7, 2026  
**Status:** Historical retrospective; completed changes, troubleshooting observations, and planned work distinguished below.

## Overview

My Unraid homelab began as a dedicated storage and media server built on an older AMD FX platform. Over time, I expanded it into a self-hosted infrastructure environment supporting GPU-accelerated media streaming, DNS filtering, automated media management, monitoring, secure remote connectivity, and disaster recovery.

This retrospective records the work preceding my December 6 Steam Headless deployment. It was reconstructed from historical troubleshooting sessions, configuration inventories, test results, and surviving backup records. Exact dates are supplied where recoverable; the original installation date and some individual configuration changes are not established by the available records.

## Baseline infrastructure

| Component | Historical configuration |
| --- | --- |
| CPU | AMD FX-8350, eight logical CPUs |
| Motherboard | ASUS M5A99X EVO R2.0 |
| Memory | DDR3; approximately 16 GB in the later stable configuration |
| GPU | NVIDIA Quadro P2200, 5 GB |
| Boot | Unraid USB flash drive |
| Storage | Parity-protected HDD array, subsequently supplemented by a 512 GB SATA SSD cache |
| Primary workload | Plex and Docker-hosted services |
| Gaming workstation | Separate Ryzen 7 5700G / Radeon RX 6700 XT desktop |

The project deliberately reused existing equipment while developing practical infrastructure administration and troubleshooting skills. The eventual objective became consolidation of the server and gaming workstation without losing existing services or data.

## Timeline

| Period | Workstream | Recorded outcome |
| --- | --- | --- |
| August 8 | NVIDIA driver troubleshooting | P2200 detected after switching to compatible driver branch |
| August 8–September 18 | Platform stability investigation | BIOS updated and stability observed for 48 hours |
| August 16 | Plex acceleration and storage replacement | Hardware transcoding observed; failing HDD removed and SSD cache deployed |
| August 16–17 | DNS filtering | Pi-hole resolution tested successfully |
| September 5 | Cache capacity incident | Cache exhaustion and read-only Docker filesystem diagnosed |
| September 29–October 4 | Cache corruption and recovery | Offline filesystem check, XFS rebuild, application recovery and pipeline validation |
| November 8–9 | Plex and Docker maintenance | Playback/driver troubleshooting and container storage inventory |
| By November 26–28 | Monitoring and remote media | Beszel monitoring and notifications tested; bandwidth contention investigated |
| Late November–December 5 | Remote gaming and consolidation planning | Existing remote-access workflows tested; migration design developed |

## 1. GPU driver troubleshooting — August 8

I investigated why Unraid was not properly recognizing the Quadro P2200. The available troubleshooting record showed that the newer NVIDIA driver branch did not support this Pascal-generation GPU in the attempted configuration.

On Unraid 7.2.8 I switched to the compatible 580-series driver (580.173.02 at the time). The subsequent `nvidia-smi` result identified the Quadro P2200, reported 5120 MiB of VRAM, and showed approximately 39°C at idle.

Representative diagnostic commands:

```bash
lspci -nnk
nvidia-smi
```

**Outcome:** GPU recognition was restored. The successful driver selection was specific to the hardware and operating-system version in use; it is not a universal recommendation for newer GPUs.

## 2. Hardware-accelerated Plex — August 16

I configured Plex to use the Quadro P2200 for supported hardware-accelerated media transcoding.

Historical test notes recorded approximately 3% CPU utilization for an HEVC hardware-transcoding test compared with approximately 579% during an AV1 workload. These are individual observations, not a controlled codec comparison. The P2200 does not provide hardware AV1 decoding, so codec selection matters on the older FX processor.

I used Plex playback/transcoding information and NVIDIA telemetry to distinguish GPU-assisted workloads from software decoding.

**Outcome:** Hardware acceleration was observed for supported media. Codec limitations remained an important consideration in media selection and remote playback performance.

## 3. Storage reliability and SSD cache — August 16

I removed a failing Seagate drive and installed a 512 GB SK hynix SC311 SATA SSD. The initial SSD SMART report showed a passing overall health status, no retired blocks reported, and SATA connectivity at 6 Gb/s.

The initial cache pool used Btrfs. Historical session notes record migration of approximately 2.89 GB of appdata and 22.5 GB of system data to the cache, while the Plex media share remained on the HDD array. Docker and VM services were subsequently brought back online.

The goal was to separate latency-sensitive application data from bulk media storage.

**Outcome:** The failing drive was removed, the new cache SSD was deployed, and application storage was moved to the cache. SMART health was a point-in-time indicator, not a guarantee of future reliability.

## 4. Pi-hole DNS filtering — August 16–17

I deployed Pi-hole in Docker and investigated a DNS connectivity problem related to the container's network configuration. After correcting the DNS listening behavior, a client-side DNS lookup succeeded, and normal browsing/DNS operation was confirmed on the PC.

Representative validation:

```bash
nslookup example.com <dns-server-address>
```

I also completed a router firmware update during this period. By the later configuration review, router DHCP was distributing Pi-hole as the primary DNS resolver and the server had an address reservation. The precise date of that later router configuration is not established.

**Outcome:** Local DNS filtering was functional. DNS availability and access scope are separate operational considerations, particularly during server maintenance.

## 5. Platform stability — August–September

The older FX platform experienced BIOS freezes and inconsistent memory recognition. I investigated firmware, memory configuration, temperatures, and system stability rather than immediately replacing the platform.

Historical notes record a motherboard BIOS update from 1503 to 2501 and conservative settings including a 200 MHz CPU bus, DDR3-1333 memory, and disabled C1E/Core C6 power-saving states. By September 18, the server had remained stable for 48 hours.

**Outcome:** Stability improved during the observed test period. The underlying cause of the earlier freezes was not conclusively isolated. These firmware settings are historical observations, not recommendations for other systems.

## 6. Cache exhaustion and filesystem recovery — September–October

### September 5: Capacity incident

The 477 GiB cache filesystem reached near-total capacity: approximately 475 GiB used with only about 64 KiB free. Docker's image became read-only and Btrfs reported I/O errors.

I identified a temporary media-management test directory consuming approximately 449 GiB, including 426 GiB of downloads and 24 GiB of media. The obsolete test data was approved for removal.

This incident demonstrated the need for capacity limits and free-space monitoring, especially when download staging shares and application data reside on the same physical SSD.

### September 29–30: Investigation

A subsequent Btrfs scrub processed approximately 59.66 GiB without reporting new scrub errors, although historical corruption counters and Docker image problems remained. SSD SMART checks did not identify reallocated sectors, uncorrectable errors, or interface CRC errors in the reported results.

A clean scrub or SMART result did not eliminate the possibility of filesystem-level metadata damage.

### October 3–4: Recovery

An offline read-only filesystem check was used to investigate the remaining problems. Historical recovery notes recorded metadata corruption. I rebuilt the cache using XFS, created a fresh Docker image, and restored application data and the libvirt image from recovery copies.

The cache rebuild and restoration were deliberate recovery actions, not an in-place filesystem conversion. Existing recovery records include an October 3 cache backup and an October 4 application backup.

Post-recovery checks showed working application services and no XFS, I/O, or kernel errors in the observed validation period.

**Outcome:** The cache and application environment were recovered. Later records confirm the cache remained in service. A definitive physical cause of the corruption was not established.

### Lessons learned

- Monitor actual available cache space, not just array utilization.
- Keep application state outside disposable container images.
- Preserve recovery copies before destructive filesystem operations.
- Treat filesystem diagnostics and SMART reports as complementary evidence.
- Validate application functionality after recovery, rather than relying solely on a successful mount.

## 7. Media automation architecture and recovery tests — October 4

I developed a containerized media-management workflow with Seerr, Sonarr, Radarr, Prowlarr, qBittorrent, and Plex.

The design uses a shared data hierarchy so the automation applications can work with compatible paths across download and media directories. This supports hardlinks and avoids unnecessary duplicate copies when source and destination are on the same filesystem.

```mermaid
flowchart LR
    U[Media request] --> S[Seerr]
    S --> R[Radarr / Sonarr]
    R <--> P[Prowlarr]
    R --> Q[qBittorrent]
    Q --> I[Import and organize]
    I --> L[Media library]
    L --> M[Plex]
```

Historical October 4 validation notes recorded:

- A successful end-to-end movie request and import through Seerr, Radarr, qBittorrent, and Plex.
- A successful TV workflow involving eight episodes.
- Hardlink verification using identical inode numbers and a link count of two.
- Successful Plex scanning and analysis of the imported media.

Representative read-only hardlink verification, using illustrative paths on the same filesystem:

```bash
stat -c 'inode=%i links=%h file=%n' /path/to/downloaded-file /path/to/imported-file
```

**Outcome:** The recovered automation pipeline passed movie and television workflow tests, with hardlinks demonstrated in the observed test. This is evidence for that specific import workflow, not a guarantee that every future import will hardlink.

## 8. Docker services and maintenance — November

The server evolved into a multi-service Docker host. November inventories show the media stack, Plex, Pi-hole, Cloudflare Tunnel, and ClamAV in operation. Additional services such as Jellyfin, Cinephage, NZBGet, and Agent Zero were explored or appeared in historical templates; they should not be assumed to have remained in production.

I inspected container images and writable-layer sizes to understand Docker storage consumption. A November inventory identified a large experimental Agent Zero image and relatively small writable layers for several routine applications.

I also investigated a later Plex playback issue and NVIDIA driver helper failures on the existing platform. An attempted HEVC playback adjustment produced choppy streaming; the issue required further troubleshooting. A driver helper attempt in November returned an error, and the historical record does not establish an immediate resolution to that particular attempt. Later successful GPU validation is documented separately in the December 6 journal.

I continued using persistent appdata storage so that recreating containers would not inherently require rebuilding all application configurations.

**Outcome:** The multi-service environment remained operational. Not every experimental container or driver troubleshooting attempt resulted in a confirmed permanent change.

## 9. Infrastructure monitoring — November 26–27

I deployed Beszel and its agent for host and container resource monitoring. Historical logs showed the agent establishing a WebSocket connection to the monitoring hub, and running NVIDIA telemetry inside the agent successfully reported the Quadro P2200.

I configured disk monitoring, automatic startup, and alerting. Notification testing confirmed delivery of an alert and a Healthchecks.io/ntfy test message.

The monitoring environment supported visibility into CPU, memory, storage, network activity, Docker workloads, and GPU telemetry where supported.

**Outcome:** Host/agent connectivity, GPU access, disk mappings, alert delivery, and autostart configuration were observed or confirmed. Additional notification integrations were explored; their exact completion status is not fully recoverable.

## 10. Remote Plex playback troubleshooting — November 28

I investigated buffering affecting remote media playback using Beszel telemetry rather than relying solely on internet speed tests.

During an observed incident, qBittorrent upload activity coincided with Plex buffering. Stopping qBittorrent was followed by a redistribution of observed upload bandwidth, supporting the hypothesis that concurrent traffic was contributing to contention.

The historical telemetry included an upload plateau near 27 Mbps, below a previously reported nominal upload capacity. These observations were not sufficient to establish a definitive ISP limit or a universal root cause for buffering.

I evaluated playback quality, codec/transcoding behavior, and download-client bandwidth management. A separate episode with an unexpected French-only audio track was also investigated; a completed replacement or repair is not documented.

**Outcome:** A plausible contention source was identified and tested. Permanent elimination of buffering was not established during that historical incident. Further bandwidth and bufferbloat testing is recorded in the December 6 journal.

## 11. Remote connectivity and application publishing

By the end of the period, the broader homelab work included Cloudflare Tunnel for an externally published application and Tailscale for remote connectivity.

The project explored authenticated remote access without requiring direct publication of server management interfaces. I also investigated remote gaming with Sunshine and Moonlight on the separate gaming workstation, using Tailscale and troubleshooting direct versus relayed connections. Historical notes associate an exit-node configuration change with resolving a Moonlight RTSP connection error, but the exact date and full diagnostic record for that change were not recovered.

These earlier efforts informed the subsequent Steam Headless deployment. They should not be confused with the later Cloudflare Access email-allowlist remediation or the December 6 containerized gaming tests.

**Outcome:** Remote-access and gaming workflows were explored and established sufficiently to proceed with the next phase; the exact configuration history and WAN performance remain incompletely documented.

## 12. Server consolidation design — November–December 5

I evaluated replacing the aging FX platform while avoiding unnecessary purchases and retaining existing storage and media services.

Options included reusing the Ryzen 7 5700G and DDR4 memory from my gaming workstation, higher-core-count AM4 processors, and newer Intel/AMD platforms. I investigated motherboard expansion, SATA connectivity, GPU slot spacing, IOMMU isolation, PCIe passthrough, and hardware media encoding as part of the design process.

By December 5, the preferred approach was to reuse the existing Ryzen 7 5700G, 32 GB DDR4, Radeon RX 6700 XT, Quadro P2200, Unraid case, boot USB, and storage. An ASUS TUF Gaming X570-Plus Wi-Fi motherboard and modular 850 W power supply had been arranged for later collection.

Rather than starting with Windows virtualization, I elected to evaluate a containerized Linux gaming workload before the physical migration.

**Status as of December 5:** Design and procurement arrangements only. The new motherboard and PSU had not yet been collected or installed. AMD gaming acceleration in Unraid, hardware migration, and final dual-GPU operation were not yet validated.

## 13. Recovery and storage upgrade planning

Historical backups and cache recovery copies formed the basis of the subsequent migration preparation. I also evaluated larger CMR SATA drives for array expansion, and a UPS for graceful shutdown.

Storage purchasing and UPS installation were still planned work, not completed infrastructure changes. Likewise, a new router and a separate Active Directory lab were future projects.

## Skills demonstrated across the historical project

| Domain | Practical experience |
| --- | --- |
| Linux administration | Hardware diagnostics, filesystem investigation, process and storage inspection |
| Storage engineering | Parity-aware storage management, cache deployment, SMART testing, filesystem recovery |
| Container operations | Persistent volumes, service deployment, application recovery and image management |
| Media infrastructure | Hardware transcoding, codec limitations, request/import workflows and hardlinks |
| Networking | DNS filtering, router administration, remote connectivity and traffic contention analysis |
| Observability | Agent/hub monitoring, GPU telemetry, notifications and resource correlation |
| Disaster recovery | Backup creation, recovery planning, application restoration and validation |
| Architecture | Hardware reuse, workload separation, migration planning and compatibility assessment |

## Continuation of the project

- [December 6 — Steam Headless proof of concept and migration preparation](2026-12-06.md)
- [December 7 — Backup integrity, security assessment and Zero Trust access](2026-12-07.md)

## Historical evidence and limitations

This document is a retrospective, not a contemporaneous daily log. It relies on retained user-reported results, historical troubleshooting summaries, configuration records, and available diagnostic evidence. Some intermediate steps, dates, and failed experiments could not be reconstructed in full. Where outcomes are uncertain, they are marked as such rather than presented as verified accomplishments.

Private addresses, credentials, domain names, device identifiers, raw logs, and configuration-specific unresolved security weaknesses are deliberately omitted. The report is intended as a public technical portfolio, not a complete backup or deployment guide.
