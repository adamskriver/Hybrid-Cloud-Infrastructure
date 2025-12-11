# Case Study: Hybrid Cloud Infrastructure for Secure Application Delivery

## 1. Executive Summary

The BLACKWOOD project is a proof-of-concept demonstrating a secure, automated, and observable hybrid cloud infrastructure. It is designed to deliver self-hosted applications by integrating on-premise compute resources with a lean cloud-based edge. This architecture provides a cost-effective model for leveraging powerful on-premise hardware (e.g., for GPU-intensive tasks) while maintaining a secure and scalable public-facing presence. The project showcases core DevOps competencies in infrastructure automation, security, CI/CD, and monitoring.

## 2. Architecture Overview

The infrastructure employs a hybrid model to optimize for cost, performance, and security:

- **Cloud Edge Node:** A lightweight Linux VPS (Debian) serves as a secure public gateway. It runs Nginx for reverse proxying and WireGuard for encrypted VPN tunneling. All inbound public traffic is terminated and inspected at this node before being securely routed to the internal network.
- **On-Premise Data Plane:** A private network hosting virtualized and bare-metal servers where stateful applications and performance-intensive workloads reside (e.g., AI/ML model endpoints, CI/CD runners, and internal services).
- **Secure Traffic Flow:** Public DNS resolves to the cloud edge node. Nginx then proxies authorized requests through the encrypted WireGuard tunnel to the appropriate back-end service on the private network. This architecture completely abstracts the on-premise network, hiding its public IP and minimizing its attack surface.

## 3. Core DevOps Competencies Demonstrated

This project validates expertise in the following DevOps domains:

- **Infrastructure as Code (IaC) & Automation:**
  - Automated provisioning of cloud and on-premise nodes using PowerShell and cloud-init scripts.
  - Configuration management for core services (Nginx, WireGuard, Docker) is scripted to ensure repeatability and reduce manual error.
  - Templated configurations for Nginx sites and WireGuard peers allow for rapid and consistent onboarding of new services.

- **Security & Network Architecture (DevSecOps):**
  - Implementation of a defense-in-depth strategy by using a cloud-based reverse proxy to shield the private network.
  - End-to-end traffic encryption using WireGuard VPN tunnels between the cloud edge and the on-premise network.
  - Automated SSL certificate management with Certbot for all public-facing endpoints.
  - Strict, scripted firewall rules are enforced at both the cloud and on-premise layers.

- **Observability & Monitoring:**
  - A centralized monitoring stack using Prometheus and Grafana provides real-time visibility into system and application health across the hybrid environment.
  - Dashboards are configured in Grafana for at-a-glance health checks and incident analysis.
  - Custom metrics collection is implemented, including scraping GPU performance data from Windows-based nodes using `nvidia_gpu_exporter` and PowerShell automation.

- **CI/CD Pipeline Implementation:**
  - Automated deployment pipelines are utilized for deploying and updating select services, demonstrating a practical understanding of continuous delivery principles.

## 4. Example Hosted Applications

The following applications are deployed and managed within this infrastructure, showcasing its versatility:

- **RecipeFlow:** A modern, high-performance web application for managing structured recipe collections, built with Deno and TypeScript.
- **GalleryMD:** A lightweight, Docker-ready web application that dynamically creates a web gallery from a directory of Markdown files.

## 5. Security Posture & Best Practices

- All sensitive data, including credentials and internal IP addresses, are programmatically managed and obfuscated in documentation.
- The principle of least privilege is applied via tightly scoped firewall rules and network segmentation.
- All infrastructure-as-code scripts and configurations are stored in version control to track changes and facilitate auditing.

## 6. Outcomes & Future Enhancements

**Outcomes:**

- Successfully created a resilient and secure hybrid infrastructure that is both performant and cost-effective.
- Developed a repeatable, automated process for deploying and managing new services.
- Established a robust monitoring framework for proactive issue detection and performance analysis.

**Future Enhancements:**

- **Expand IaC Coverage:** Migrate PowerShell scripts to a dedicated IaC tool like Terraform or Bicep (available for RecipeFlow+Azure) for declarative infrastructure management.
- **Mature CI/CD Process:** Integrate automated testing (unit, integration, security scanning) into the deployment pipelines.
- **Harden Security:** Implement a centralized secrets management solution (e.g., HashiCorp Vault or Azure Key Vault) and enforce multi-factor authentication (MFA) on critical services.
- **Improve Alerting:** Configure proactive alerting within Grafana to notify on key metric thresholds or anomalies.
- **Custom GPU Metrics:** Scraping GPU performance data from Windows-based nodes using `nvidia_gpu_exporter` and PowerShell automation.

---
*This document outlines a technical case study. All sensitive details have been obfuscated.*
