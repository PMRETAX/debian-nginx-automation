#!/bin/bash

set -e

apt update 
apt install -y nginx zabbix-agent

systemctl start nginx
systemctl enable nginx

IP_ADDR=$(hostname -I | awk '{print $1}')
HOSTNAME_VAL=$(hostname)


sudo tee /var/www/html/index.html > /dev/null <<EOF
<!DOCTYPE html>
<html lang = "hu">
<head>
	<meta charset = "UTF-8">
	<title>Linux VM Status</title>
</head>
<body>
	<h1>NGINX Fut a VM-en</h1>
	<p><strong>Hostname: </strong> ${HOSTNAME_VAL}</p>
	<p><strong>IP cím: </strong> ${IP_ADDR}</p>
</body>
</html>
EOF

systemctl reload nginx

#Zabbix agent beállítása
sed -i 's/^Server=.*/Server=127.0.0.1/' /etc/zabbix/zabbix_agentd.conf
sed -i "s/^Hostname=.*/Hostname=${HOSTNAME_VAL}/" /etc/zabbix/zabbix_agentd.conf

systemctl enable zabbix-agent
systemctl restart zabbix-agent

echo "--- NGINX STATUS ---"
systemctl status nginx --no-pager

echo "--- ZABBIX STATUS ---"
systemctl status zabbix-agent --no-pager
