# Lab: Gophish Simulation & Ubuntu Outbound Logging for Wazuh
**Date:** 2026-11-29  
**Attacker / Server VM:** Kali Linux (`192.168.1.212`)  
**Target VM:** Ubuntu Linux (with Wazuh Agent)  

## 1. Objective
Set up a local phishing simulation using Gophish and Mailpit on Kali, trigger a link click from an external Ubuntu VM, and configure outbound network logging on Ubuntu to detect the connection in Wazuh.

## 2. Lab Setup & Actions Taken

### Kali Linux (Gophish & Mailpit)
- Started Gophish service via `sudo systemctl start gophish.service` (Admin UI on `127.0.0.1:3333`, Phish listener on `0.0.0.0:80`).
- Installed **Mailpit** as a local SMTP catcher (`127.0.0.1:1025`) and web inbox (`http://192.168.1.212:8025`).
- Built and launched a Gophish campaign pointing to `http://192.168.1.212`.
- Confirmed **Clicked Link** telemetry in Gophish when accessed from the Ubuntu VM.

### Ubuntu Target VM (Network Telemetry)
- Added an `iptables` rule to log outbound HTTP traffic to Kali into `/var/log/syslog`:
  ```bash
  sudo iptables -A OUTPUT -p tcp -d 192.168.1.212 --dport 80 -j LOG --log-prefix "PHISH_SIM_OUTBOUND: "
  ```

## 3. Next Steps (In Progress)
- Verify `PHISH_SIM_OUTBOUND` entries in Ubuntu's `/var/log/syslog`.
- Add custom Wazuh detection rule (`Rule ID 100500`) in `local_rules.xml` to alert on the outbound connection.
- Save the custom XML rule into `detections/gophish-rules.xml`.
