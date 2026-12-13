# Debian 12 Server & Zabbix Monitoring Automation (`v2.0.0`)

Automated Bash provisioning script for **Debian 12 (Bookworm)** that deploys a hardened web and monitoring stack from a clean base installation.

## Overview

Version `2.0.0` upgrades the initial Nginx deployment into a complete, firewall-protected monitoring server:

- **UFW Firewall Hardening:** Default deny incoming, allow outgoing, explicitly permitting only SSH (`22/tcp`), HTTP status page (`80/tcp`), and Zabbix Web UI (`8080/tcp`).
- **MariaDB Database:** Automated creation of the `zabbix` database (`utf8mb4` character set), dedicated user privileges, and Zabbix 6.0 SQL schema import.
- **Zabbix 6.0 LTS Stack:** Installs and configures `zabbix-server-mysql`, `zabbix-agent`, `zabbix-frontend-php`, and `php8.2-fpm`.
- **Dual-Port Nginx Setup:**
  - **Port `80`:** Custom dark-themed HTML server status page displaying hostname, IP address, firewall status, and quick link to Zabbix.
  - **Port `8080`:** Zabbix Web Frontend configured via `/etc/nginx/conf.d/zabbix.conf`.

## Repository Structure

- `setup-v2.sh` — Full v2.0 automation script (UFW, MariaDB, Zabbix 6.0 Server + Agent + Web UI, Nginx).
- `setup.sh` — Initial v1.0 Nginx status page deployment script.

## Quick Start (v2.0)

1. Copy `setup-v2.sh` to your Debian 12 server:
   ```bash
   scp setup-v2.sh user@<SERVER_IP>:~/

### Screenshots (v2.0.0)

**1. Automated Deployment, UFW Rules & Service Health**
![v2.0 Deployment & Service Health](v2-deployment-terminal.png)

**2. Nginx Server Status Page (Port 80)**
![v2.0 Nginx Status Page](v2-status-page.png)

**3. Zabbix 6.0 Monitoring Dashboard (Port 8080)**
![Zabbix 6.0 Dashboard](v2-zabbix-dashboard.png)
