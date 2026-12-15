#!/bin/bash

cat << 'EOF' > brute_force_sample.json
{
  "timestamp": "2026-12-15T17:45:00Z",
  "agent": "ubuntu-2204-agent",
  "rule": {
    "level": 10,
    "description": "PAM: Multiple failed login attempts.",
    "mitre": {"id": ["T1110"], "tactic": ["Credential Access"], "technique": ["Brute Force"]}
  },
  "srcip": "192.168.1.99",
  "dstuser": "root"
}
EOF

cat brute_force_sample.json | ollama run llama3.1:8b "Act as a Tier-1 SOC Analyst. Summarize this Wazuh alert in 3 simple bullet points and explain what I should check next."
Use code with caution.

Option B: Start completely outside any Git repo

If you want a separate scratch folder that isn't tracked by Git at all, create it in /tmp or a separate folder outside your repo path:
bash
mkdir -p ~/scratch-ai && cd ~/scratch-ai
Use code with caution.
Try running Option A so it matches your Wazuh T1110 brute force lab, and paste what llama3.1:8b outputs!
• 
github.com
GitHub - armboost/wazuh-learning-journey: Wazuh Journal · GitHub
