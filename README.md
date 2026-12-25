# Team 13 — Internet and Intranet Lab

Bachelor in Computer Engineering (BCT) · IOE Pulchowk Campus

## Team Members
| Name | Roll Number |
| :--- | :--- |
| Roshan Rijal | 079BCT072 |
| Prabesh Regmi | 079BCT058 |
| Prashant Gyawali | 079BCT062 |

## Lab Domain & Network Plan
- **Primary lab domain:** `team13.bct.lab`
- **Secondary mail domain (Lab 4):** `team13b.bct.lab`
- **Host-only subnet:** `192.168.56.0/24` / `2001:db8:56::/64`

| Machine | Hostname | IPv4 Address(es) | IPv6 Address(es) | Role |
| :--- | :--- | :--- | :--- | :--- |
| **VM1** | `ns1.team13.bct.lab` | `192.168.56.10` (ns1)<br>`192.168.56.20` (web)<br>`192.168.56.30` (mail) | `2001:db8:56::10`<br>`2001:db8:56::20`<br>`2001:db8:56::30` | Primary DNS, Web/Docker, Mail, CMS, Squid |
| **VM2** | `ns2.team13.bct.lab` | `192.168.56.11` | `2001:db8:56::11` | Secondary DNS, Mail (`team13b.bct.lab`) |
| **Laptop** | — | `192.168.56.1` | `2001:db8:56::1` | Test client (browser, Thunderbird, Wireshark, Packet Tracer) |

## Repository Layout
- `lab0-setup/` — Provisioning script, Netplan YAML, `hosts` snippet, verification screenshots
- `lab1-dns/` — BIND9 config, forward/reverse zone files, `dig` outputs
- `lab2-web/` — Nginx server block, SQL scripts, PHP/framework project site
- `lab3-docker/` — `compose.yaml`, `Dockerfile`, `nginx.conf`, `.env.example`
- `lab4-mail/` — Postfix/Dovecot configs, updated zone files, `swaks` outputs
- `lab5-cms/` — Drupal/Joomla `compose.yaml`, Nginx block, backups
- `lab6-proxy/` — Squid `squid.conf`, `blocked.txt`, Nginx `lb.conf`, `compose.yaml`
- `lab7-pt/` — Packet Tracer `.pkt` file, running configs, test plan
- `lab8-design/` — Design report, draw.io topologies, BoQ & cost estimate, slides
