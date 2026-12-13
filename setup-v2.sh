#!/bin/bash
set -e

# --- Configuration ---
DB_NAME="zabbix"
DB_USER="zabbix"
DB_PASS="ZabbixPass123!"
HOSTNAME=$(hostname)
IP_ADDR=$(hostname -I | awk '{print$1}')

echo "=== Starting Debian 12 Server & Zabbix v2.0 Automation ==="

# 1. Install Zabbix 6.0 LTS Repository
echo "[1/6] Adding Zabbix 6.0 Repository..."
wget -q https://repo.zabbix.com/zabbix/6.0/debian/pool/main/z/zabbix-release/zabbix-release_latest_6.0+debian12_all.deb
dpkg -i zabbix-release_latest_6.0+debian12_all.deb
rm -f zabbix-release_latest_6.0+debian12_all.deb
apt-get update -y

# 2. Install UFW, MariaDB, Nginx, and Zabbix Stack
echo "[2/6] Installing UFW, MariaDB, Nginx, and Zabbix packages..."
DEBIAN_FRONTEND=nointeractive apt-get install -y \
 ufw mariadb-server nginx \
 zabbix-server-mysql zabbix-frontend-php zabbix-nginx-conf zabbix-sql-scripts zabbix-agent

# 3. Configure & Enable UFW Firewall
echo "[3/6] Configuring UFW Firewall..."
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 8080/tcp
ufw --force enable

# 4. Setup MariaDB & Import Zabbix Schema
echo "[4/6] Configuring MariaDB and importing Zabbix schema..."
systemctl enable --now mariadb

mysql -e "DROP DATABASE IF EXISTS ${DB_NAME};"
mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
mysql -e "SET GLOBAL log_bin_trust_function_creators = 1;"
mysql -e "FLUSH PRIVILEGES"

zcat /usr/share/zabbix-sql-scripts/mysql/server.sql.gz | mysql --default-character-set=utf8mb4 -u"${DB_USER}" -p"${DB_PASS}" "${DB_NAME}"
mysql -e "SET GLOBAL log_bin_trust_function_creators = 0;"

# 5. Configure Zabbix Server & Nginx (Port 80 Status Page + Port 8080 Zabbix UI)
echo "[5/6] Configuring Zabbix Server and Nginx..."
sed -i "s/^# DBPassword=/DBPassword=${DB_PASS}/" /etc/zabbix/zabbix_server.conf

sed -i 's/^#[[:space:]]*listen[[:space:]]*8080;/	listen	  8080;/' /etc/nginx/conf.d/zabbix.conf
sed -i 's/^#	server_name	example.com;/	server_name	_;/' /etc/nginx/conf.d/zabbix.conf

cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
  <title>Server Status - ${HOSTNAME}</title>
  <style>
    body { font-family: Arial, sans-serif; background: #0f172a; color: #e2e8f0; text-align: center; padding-top: 60px; }
    .card { background: #1e293b; display: inline-block; padding: 30px 50px; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.4); }
    h1 { color: #38bdf8; }
    .ok { color: #4ade80; font-weight: bold; }
  </style>
</head>
<body>
  <div class="card">
    <h1>NGINX Fut a VM-en (v2.0)</h1>
    <p><strong>Hostname:</strong> ${HOSTNAME}</p>
    <p><strong>IP Address:</strong> ${IP_ADDR}</p>
    <p><strong>Firewall (UFW):</strong> <span class="ok">ACTIVE</span></p>
    <p><strong>Zabbix Web UI:</strong> <a style="color:#38bdf8;" href="http://${IP_ADDR}:8080">http://${IP_ADDR}:8080</a></p>
  </div>
</body>
</html>
EOF

# 6. Enable & Restart All Services
echo "[6/6] Starting and enabling services..."
systemctl restart zabbix-server zabbix-agent nginx php8.2-fpm
systemctl enable zabbix-server zabbix-agent nginx php8.2-fpm

echo ""
echo "=== Deployment Complete! ==="
echo "Status page: http://${IP_ADDR}"
echo "Zabbix UI: http://${IP_ADDR}:8080 (Default login: Admin / zabbix)"
echo ""
echo "--- UFW Status ---"
ufw status
echo "--- Service Health ---"
systemctl is-active mariadb zabbix-server zabbix-agent nginx php8.2-fpm
