# Hybrid Cloud Infrastructure

A comprehensive infrastructure-as-code project demonstrating hybrid cloud architecture with secure networking, observability, and DevOps best practices.

## ▣ Overview

This project showcases a production-ready hybrid cloud design spanning:
- **Cloud Edge**: Vultr-hosted reverse proxy and edge services
- **On-Premises**: Proxmox hypervisor with VMs for monitoring, databases, and applications
- **Secure Networking**: WireGuard VPN connecting cloud and on-prem environments
- **Complete Observability**: Prometheus + Grafana monitoring stack with 50+ dashboards and queries

## ◈ Key Features

### Architecture
- **Defense-in-depth**: Public traffic never touches home network directly
- **Multi-cloud**: Oracle Cloud, Azure, Vultr experience and comparison
- **IaC**: PowerShell/Bash automation for reproducible deployments
- **VM Templating**: Rapid server provisioning with Proxmox

### Monitoring & Observability
- **Prometheus**: Multi-target metrics collection (Linux, Windows, Nginx)
- **Grafana**: Pre-built dashboards for infrastructure monitoring
- **Alert Rules**: CPU, memory, disk, and service availability monitors
- **PromQL**: 50+ documented query examples

### Security
- **WireGuard VPN**: Site-to-site encrypted connections
- **SSL/TLS**: Automated certificate management with Certbot
- **Firewall Rules**: Network segmentation and access control
- **SSH Hardening**: Key-based authentication across infrastructure

## ◘ Documentation

- **[Case Study](docs/CASESTUDY.md)** — Executive summary and key decisions
- **Architecture**
  - [Hybrid Cloud Design](docs/architecture/hybrid-cloud-design.md) — System architecture and topology
  - [Cloud Provider Comparison](docs/architecture/cloud-provider-comparison.md) — Multi-cloud evaluation
- **Monitoring**
  - [Setup Guide](docs/monitoring/setup.md) — Deploy the monitoring stack
  - [PromQL Examples](docs/monitoring/promql-examples.md) — 50+ query examples
  - [Quick Reference](docs/monitoring/quick-reference.md) — Commands and checklists
- **Case Studies**
  - [Immich Metadata Migration](docs/case-studies/immich-metadata-migration.md) — Google Takeout integration

## ▶ Quick Start

### Prerequisites
- Windows PC with PowerShell or Linux/Mac with bash
- SSH key pair for server access
- Docker and Docker Compose installed on target VMs

### Deploy Monitoring Stack

```bash
# From root directory
./setup_bwmonitor.sh          # Configure monitoring VM
./deploy-monitoring.sh         # Start Prometheus & Grafana
```

Or use the PowerShell helper:

```powershell
.\copy-to-bwmonitor.ps1        # Copy files to VM
```

## ▤ Infrastructure Topology

```
┌─────────────────────────────────────────────────────┐
│            Public Internet                           │
├─────────────────────────────────────────────────────┤
│  Vultr Cloud (Edge)                                  │
│  ┌────────────────────────────────────────────────┐ │
│  │ Nginx Reverse Proxy (Public IP)                │ │
│  │ - SSL/TLS termination                          │ │
│  │ - Service routing                              │ │
│  └────────────────────────────────────────────────┘ │
│               ↕ WireGuard VPN                        │
└─────────────────────────────────────────────────────┘
          ↓
┌─────────────────────────────────────────────────────┐
│  On-Premises (Home Lab)                              │
│  ┌────────────────────────────────────────────────┐ │
│  │ Proxmox Hypervisor                             │ │
│  ├──────────────────────────────────────────────┤ │
│  │ VM: Monitoring (Prometheus, Grafana)         │ │
│  │ VM: Database (PostgreSQL)                     │ │
│  │ VM: Applications                              │ │
│  │ VM: Media Services                            │ │
│  └────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────┐ │
│  │ Windows Host (Development)                    │ │
│  └────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────┘
```

## ◆ Tech Stack

| Component | Technology |
|-----------|-----------|
| **Hypervisor** | Proxmox VE |
| **Containerization** | Docker & Docker Compose |
| **Monitoring** | Prometheus + Grafana |
| **Networking** | WireGuard VPN, Nginx |
| **Automation** | PowerShell, Bash |
| **Databases** | PostgreSQL |
| **IaC** | Cloud-init, Terraform (samples) |

## ■ Documentation Structure

```
docs/
├── CASESTUDY.md                          # Executive summary
├── architecture/
│   ├── hybrid-cloud-design.md            # System topology & decisions
│   └── cloud-provider-comparison.md      # Multi-cloud analysis
├── monitoring/
│   ├── setup.md                          # Deployment guide
│   ├── promql-examples.md                # 50+ query examples
│   └── quick-reference.md                # Commands & checklists
└── case-studies/
    └── immich-metadata-migration.md      # Data migration example
```

## ◉ Security Notes

- All sensitive details (IPs, domains, credentials) have been obfuscated
- SSH keys are excluded from this repository
- Use environment files (`.env`) for configuration, never commit credentials
- Review `.gitignore` for excluded patterns

## ◐ DevOps Competencies Demonstrated

- ☑ **Infrastructure as Code**: Automated VM provisioning & configuration
- ☑ **Containerization**: Docker Compose multi-service orchestration
- ☑ **Monitoring & Observability**: Complete metrics collection and visualization
- ☑ **Security Architecture**: Defense-in-depth, VPN, SSL/TLS, firewall rules
- ☑ **Multi-Cloud**: Experience across Azure, OCI, Vultr
- ☑ **Scripting**: PowerShell and Bash automation
- ☑ **Networking**: VPN, reverse proxy, DNS, network segmentation
- ☑ **CI/CD**: GitHub Actions deployment pipelines

## ▬ Learning Path

1. **Understand the Architecture**: Read [Hybrid Cloud Design](docs/architecture/hybrid-cloud-design.md)
2. **Explore Monitoring**: Review [Setup Guide](docs/monitoring/setup.md) and [PromQL Examples](docs/monitoring/promql-examples.md)
3. **Deploy**: Follow deployment scripts and run the monitoring stack
4. **Extend**: Customize configs for your infrastructure

## ◇ Contributing

This is a portfolio project. For questions or suggestions about the architecture, infrastructure patterns, or DevOps practices, feel free to open an issue.

## ▭ License

MIT License - Feel free to use this as a reference for your own infrastructure projects.

## ◎ Related Projects

- [Immich Metadata Migration](docs/case-studies/immich-metadata-migration.md) — Photo library automation
- Cloud Provider Evaluations — AWS, Azure, OCI comparison for edge computing

---

**Last Updated**: December 2025  
**Status**: Production-ready infrastructure design  
**Target Audience**: Platform engineers, DevOps professionals, infrastructure architects
