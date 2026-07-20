# Grafana 11 OSS - Instalador Automatizado para Debian 12

Instalador automatizado do **Grafana 11 OSS** para **Debian 12**, com instalação da versão mais recente da série 11, configuração do Nginx como proxy reverso e instalação automática do plugin oficial do Zabbix.

## Recursos

- Instala automaticamente o Grafana 11 OSS
- Instala a versão mais recente da série 11
- Bloqueia atualização automática para Grafana 12+
- Instala e configura o Nginx como Proxy Reverso
- Configura o Grafana para escutar apenas em localhost
- Instala automaticamente o Plugin Zabbix
- Corrige permissões do diretório de plugins
- Habilita e inicia automaticamente os serviços
- Compatível com Debian 12 (Bookworm)

---

## Requisitos

- Debian 12
- Usuário root
- Acesso à Internet

---

# Instalação

Execute apenas um comando:

```bash
wget -O instalar-grafana11-debian12.sh https://raw.githubusercontent.com/brsxdlols/Grafana-11/main/instalar-grafana11-debian12.sh && chmod +x instalar-grafana11-debian12.sh && ./instalar-grafana11-debian12.sh
```

---

## Após a instalação

Acesse pelo navegador:

```
http://IP_DO_SERVIDOR
```

ou

```
http://SEU_DOMINIO
```

Login padrão:

```
Usuário:
admin

Senha:
admin
```

No primeiro acesso o Grafana solicitará a alteração da senha.

---

## Plugin Zabbix

Após acessar o Grafana:

```
Connections
    ↓
Data Sources
    ↓
Add Data Source
    ↓
Zabbix
```

Configure:

### URL

Caso o Zabbix esteja instalado na raiz:

```
http://IP_DO_ZABBIX/api_jsonrpc.php
```

Caso esteja em um diretório:

```
http://IP_DO_ZABBIX/zabbix/api_jsonrpc.php
```

Informe:

- Usuário
- Senha
- API Token (opcional)

Clique em:

```
Save & Test
```

---

## Serviços

Verificar status:

```bash
systemctl status grafana-server
systemctl status nginx
```

Reiniciar:

```bash
systemctl restart grafana-server
systemctl restart nginx
```

---

## Logs

Grafana

```bash
journalctl -u grafana-server -f
```

Nginx

```bash
tail -f /var/log/nginx/error.log
```

---

## Estrutura instalada

```
Grafana

/usr/share/grafana

Configuração

/etc/grafana/grafana.ini

Plugins

/var/lib/grafana/plugins

Nginx

/etc/nginx/sites-available/grafana.conf
```

---

## Versões suportadas

| Sistema | Status |
|----------|--------|
| Debian 12 | ✅ |

---

## Projeto

Desenvolvido por

**Bruno Fontes**

Network Consulting

GitHub

https://github.com/brsxdlols

---

## Licença

Este projeto é disponibilizado gratuitamente para uso e estudo.

Caso utilize ou modifique este script, mantenha os créditos ao autor.

---

## Aviso

Este instalador foi desenvolvido para ambientes Debian 12.

Não é garantido o funcionamento em outras distribuições Linux.