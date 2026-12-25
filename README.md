# Team 13 — Internet and Intranet Lab

Bachelor in Computer Engineering (BCT) · IOE Pulchowk Campus

## Team Members
| Name | Roll Number |
| :--- | :--- |
| Roshan Rijal | 079BCT072 |
| Prabesh Regmi | 079BCT058 |
| Prashant Gyawali | 079BCT062 |

## Lab Domain & Network Plan
- **Primary lab domain:** 
- **Secondary mail domain (Lab 4):** 
- **Host-only subnet:**  / 

| Machine | Hostname | IPv4 Address(es) | IPv6 Address(es) | Role |
| :--- | :--- | :--- | :--- | :--- |
| **VM1** |  |  (ns1)<br> (web)<br> (mail) | <br><br> | Primary DNS, Web/Docker, Mail, CMS, Squid |
| **VM2** |  |  |  | Secondary DNS, Mail () |
| **Laptop** | — |  |  | Test client (browser, Thunderbird, Wireshark, Packet Tracer) |

## Repository Layout
-  — Provisioning script, Netplan YAML,  snippet, verification screenshots
-  — BIND9 config, forward/reverse zone files, 
; <<>> DiG 9.18.39-0ubuntu0.24.04.9-Ubuntu <<>>
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 8124
;; flags: qr rd ra; QUERY: 1, ANSWER: 13, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 65494
;; QUESTION SECTION:
;.				IN	NS

;; ANSWER SECTION:
.			87203	IN	NS	d.root-servers.net.
.			87203	IN	NS	j.root-servers.net.
.			87203	IN	NS	g.root-servers.net.
.			87203	IN	NS	k.root-servers.net.
.			87203	IN	NS	f.root-servers.net.
.			87203	IN	NS	h.root-servers.net.
.			87203	IN	NS	m.root-servers.net.
.			87203	IN	NS	e.root-servers.net.
.			87203	IN	NS	c.root-servers.net.
.			87203	IN	NS	a.root-servers.net.
.			87203	IN	NS	l.root-servers.net.
.			87203	IN	NS	b.root-servers.net.
.			87203	IN	NS	i.root-servers.net.

;; Query time: 66 msec
;; SERVER: 127.0.0.53#53(127.0.0.53) (UDP)
;; WHEN: Fri Dec 25 15:26:15 +0545 2026
;; MSG SIZE  rcvd: 239 outputs
-  — Nginx server block, SQL scripts, PHP/framework project site
-  — , , , 
-  — Postfix/Dovecot configs, updated zone files,  outputs
-  — Drupal/Joomla , Nginx block, backups
-  — Squid , , Nginx , 
-  — Packet Tracer  file, running configs, test plan
-  — Design report, draw.io topologies, BoQ & cost estimate, slides 
