# Lab: Gophish Simulation, Mailpit Setup, and Log Review

**Date:** 2026-11-29  
**Attacker / server VM:** Kali Linux (`192.168.1.212`)  
**Target VM:** Ubuntu Linux with the Wazuh agent  
**Recording:** [`gophish-lab-2026-11-29-1552.cast`](./gophish-lab-2026-11-29-1552.cast)

## Objective

Prepare a controlled phishing-awareness lab with Gophish and a local mail catcher, then review the Kali system journal for evidence of campaign activity and useful host context. The intended next stage is to correlate a test link visit and outbound network telemetry with Wazuh alerts.

> **Scope note:** This is a lab-only simulation. Keep test messages and traffic within systems you own or are authorized to use.

## Lab setup and actions

### 1. Started Gophish

The existing lab notes record that Gophish was started as a system service:

```bash
sudo systemctl start gophish.service
```

The Admin UI was noted at `127.0.0.1:3333`, with the phishing listener configured on `0.0.0.0:80`. Campaign setup and the reported link-click test were performed in the lab; the journal excerpt below provides corroborating evidence of the Gophish results page being queried, but does not itself show a click event.

### 2. Tried MailHog, then installed Mailpit

The terminal recording shows an initial attempt to install and launch MailHog:

```bash
sudo apt update && sudo apt install mailhog -y
mailhog &
```

During `apt update`, the Docker repository for Debian `trixie` could not be verified because `/etc/apt/keyrings/docker.gpg` was missing. APT reported a signature-verification failure for that source. The Kali repository was reachable, but the subsequent launch attempt returned `mailhog: command not found`, so MailHog was not available to run.

I switched to Mailpit using its installer:

```bash
sudo sh < <(curl -sL https://raw.githubusercontent.com/axllent/mailpit/develop/install.sh)
```

The recording confirms that **Mailpit v1.34.0** was installed at `/usr/local/bin/mailpit`. I then started it in the background:

```bash
mailpit &
```

Startup output showed:

- SMTP listener on `[::]:1025`, without encryption
- HTTP interface on `[::]:8025`
- Local UI URL: <http://localhost:8025/>

Mailpit warned that the HTTP interface had no UI authentication or allowed-host restriction and could be reached by any host able to route to the interface. Keep this service restricted to the lab network or configure access controls before using it on a broader network.

### 3. Added Ubuntu outbound logging rule

The lab notes record this `iptables` rule on the Ubuntu target to log outbound TCP traffic to the Kali phishing listener on port 80:

```bash
sudo iptables -A OUTPUT -p tcp -d 192.168.1.212 --dport 80 -j LOG --log-prefix "PHISH_SIM_OUTBOUND: "
```

This rule logs matching packets; it does not block them. The next verification step is to confirm that the matching kernel messages appear in Ubuntu's system logs and are collected by the Wazuh agent.

## Journal review: what the Kali logs show

I reviewed the most recent 50 journal entries with:

```bash
sudo journalctl -n 50 --no-pager
```

The supplied excerpt contains several useful observations:

| Time shown | Evidence | What it tells me |
|---|---|---|
| Nov 29, 18:13–18:18 (`-05:00`) | `gophish` logged repeated `GET /api/campaigns/4/results?{}` requests from `127.0.0.1`; each shown request returned HTTP `200`. | The local Gophish UI was polling the results endpoint for campaign 4 and receiving successful responses. This confirms the results view was being accessed; these lines alone do **not** prove a recipient clicked a link or that an email was delivered. |
| Nov 29, 18:12 and 18:45 | Xfce session services started successfully. | Normal desktop-session activity. |
| Nov 29, 18:12 and 18:45 | VirtualBox shared-clipboard messages reported `VERR_SHCLPB_NO_DATA`. | Clipboard conversion attempts had no data in the requested format. These are incidental VM integration messages, not Gophish or Wazuh alerts. |
| Nov 29, 18:12 and 18:45 | `xfce4-screensaver-dialog` logged a PAM `setuid failed: Operation not permitted` message. | A screensaver/account integration warning. The excerpt does not show that it affected the phishing lab. |
| Nov 29, 18:15–18:45 | Periodic root cron jobs ran and completed. | Routine scheduled system activity. |
| Nov 29, 18:49 | `sudo` logged the `journalctl` command and opened a root session. | Audit evidence of this log-review command. |

The journal timestamps emitted by `gophish` include the `-05:00` local offset. Kernel messages show a different clock representation in their message text, so retain the timezone when comparing events across Kali and Ubuntu.

### What this log excerpt does not establish

The excerpt does not include a Gophish event explicitly recording a recipient opening a message or clicking a link. The successful `GET /api/campaigns/4/results` responses are requests from the local browser to the Gophish admin API, not proof of an inbound visit to the campaign landing page. To verify a click, inspect the campaign's recipient results and correlate its timestamp with Gophish access logs and the Ubuntu target's outbound log entry.

## Outcome

- MailHog was not available as a command after the package attempt.
- Mailpit v1.34.0 installed successfully and started its SMTP and HTTP listeners.
- The Kali journal shows successful local polling of campaign 4's Gophish results API.
- The supplied journal excerpt also contains routine VM desktop, cron, and sudo activity.
- Ubuntu outbound logging and Wazuh rule validation remain follow-up work; the excerpt here does not show those target-side events.

## Next steps

- [ ] Configure Gophish SMTP delivery to Mailpit on port `1025` and verify a test message appears in the Mailpit inbox.
- [ ] Verify a controlled test link visit in the Gophish campaign recipient results; record the event and timestamp.
- [ ] Confirm the Ubuntu `PHISH_SIM_OUTBOUND` log entry after the test visit.
- [ ] Verify the Ubuntu agent forwards the matching log to Wazuh.
- [ ] Add and test a narrowly scoped local Wazuh rule for the lab log message; ensure its rule ID is unused.
- [ ] Restrict Mailpit's HTTP interface to the lab network or enable access controls.
- [ ] Run Mailpit under a service manager if it needs to remain available after the shell exits.
- [ ] Resolve or remove the stale Docker APT source/keyring configuration separately; do not bypass APT signature verification.

## Recording notes

The recording shows that Mailpit was launched as a shell background job. At the end, Zsh warned that jobs were still running and then reported that one job received `SIGHUP` when the shell exited. For a service intended to persist, use a service manager rather than relying on a shell background job.
