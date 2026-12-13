# Linux Web Server & Monitoring Automation (Bash)

This is a custom Bash script I built and tested in my local VMware home lab running Debian 12. My main goal with this project was to refresh and practice the Linux system administration skills I learned in technical high school, while automating a standard server setup workflow.

## What Does the Script Do?

When running `setup.sh`, the script automatically performs the following steps:
1. Updates the package lists (`apt update`).
2. Installs the **Nginx** web server and the **Zabbix Agent** monitoring client.
3. Enables and starts both services using `systemctl`.
4. Grabs the virtual machine's current **hostname** and **IP address**, then generates a custom dynamic `index.html` status page for Nginx.
5. Configures the basic Zabbix Agent settings (`/etc/zabbix/zabbix_agentd.conf`) and restarts the service.
6. Outputs the live service status of both Nginx and Zabbix Agent at the end so everything can be verified right away.

## Environment & Tools Used

* **Virtualization:** VMware
* **Operating System:** Debian 12 (Bookworm)
* **Scripting & Utilities:** Bash, `apt`, `systemctl`, `sed`
* **Services:** Nginx, Zabbix Agent 6.0

## How to Run

1. Download or copy `setup.sh` onto your Linux machine.
2. Make the script executable:
   ```bash
   chmod +x setup.sh

## Screenshots

### Nginx Status Page in Browser
![Nginx Status Page](nginx-status.png)

### Nginx and Zabbix Agent Service Status
![Service Status](services-status.png)
