#!/bin/bash
#
# instalar-grafana11-debian12.sh
#
# Instalador automatizado do Grafana 11 + Plugin Zabbix + Nginx
# Sistema operacional: Debian 12
#
# Autor: Bruno Fontes - Network Consulting
#

set -Eeuo pipefail

LOG="/var/log/instalacao-grafana11.log"
exec > >(tee -a "$LOG") 2>&1

trap 'echo "Erro na linha ${LINENO}: ${BASH_COMMAND}"; exit 1' ERR

if [ "$(id -u)" != "0" ]; then
    echo "Execute como root."
    exit 1
fi

if ! grep -q 'VERSION_ID="12"' /etc/os-release; then
    echo "Este script suporta apenas Debian 12."
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo "==> Atualizando sistema..."
apt update

echo "==> Instalando dependências..."
apt install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    wget \
    gnupg \
    nginx

install -d -m 0755 /etc/apt/keyrings

wget -q -O /etc/apt/keyrings/grafana.asc https://apt.grafana.com/gpg-full.key

cat >/etc/apt/sources.list.d/grafana.list <<EOF
deb [signed-by=/etc/apt/keyrings/grafana.asc] https://apt.grafana.com stable main
EOF

apt update

VERSION=$(apt-cache madison grafana | awk '{print $3}' | grep '^11\.' | sort -V | tail -1)

if [ -z "$VERSION" ]; then
    echo "Nenhuma versão Grafana 11 encontrada."
    exit 1
fi

echo "==> Instalando Grafana $VERSION..."
apt install -y --allow-downgrades grafana="$VERSION"

apt-mark hold grafana

cp /etc/grafana/grafana.ini /etc/grafana/grafana.ini.bkp

sed -ri \
-e 's|^;?http_addr *=.*|http_addr = 127.0.0.1|' \
-e 's|^;?domain *=.*|domain = localhost|' \
-e 's|^;?root_url *=.*|root_url = %(protocol)s://%(domain)s/|' \
/etc/grafana/grafana.ini

mkdir -p /var/lib/grafana/plugins
chown -R grafana:grafana /var/lib/grafana

echo "==> Instalando Plugin Zabbix..."

/usr/share/grafana/bin/grafana cli \
  --homepath "/usr/share/grafana" \
  --config "/etc/grafana/grafana.ini" \
  plugins install alexanderzobnin-zabbix-app

chown -R grafana:grafana /var/lib/grafana/plugins

cat >/etc/nginx/sites-available/grafana.conf <<'EOF'
map $http_upgrade $connection_upgrade {
    default upgrade;
    '' close;
}

server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:3000;

        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
EOF

rm -f /etc/nginx/sites-enabled/default
ln -sf /etc/nginx/sites-available/grafana.conf /etc/nginx/sites-enabled/grafana.conf

nginx -t

systemctl enable grafana-server nginx
systemctl restart grafana-server
systemctl restart nginx

echo
echo "========================================="
echo " Instalação concluída!"
echo "========================================="
echo
echo "URL: http://IP_DO_SERVIDOR"
echo "Usuário: admin"
echo "Senha: admin"
echo
echo "Plugin Zabbix instalado."
echo "Grafana bloqueado na versão 11."
