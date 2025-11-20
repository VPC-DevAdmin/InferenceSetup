# Intel® AI for Enterprise Inference — User Guide

## Table of Contents
- [Overview](#overview)
- [Prerequisites](#prerequisites)
  - [1. System Requirements](#1-system-requirements)
  - [2. SSH Key Setup](#2-ssh-key-setup)
  - [3. DNS and SSL/TLS Setup](#3-dns-and-ssltls-setup)
  - [4. Hugging Face Token Setup](#4-hugging-face-token-setup)
- [Single Node Deployment Guide](#single-node-deployment-guide)
  - [1. Clone the Repository](#1-clone-the-repository)
  - [2. Configure the Setup Files and Environment](#2-configure-the-setup-files-and-environment)
  - [3. Run the Deployment](#3-run-the-deployment)
  - [4. Verify the Deployment](#4-verify-the-deployment)
  - [5. Test the Inference](#5-test-the-inference)
- [Troubleshooting](#troubleshooting)
- [Summary](#summary)

---

## Overview
This guide walks you through the setup and deployment of **Intel® AI for Enterprise Inference**, both in **single-node** environment.  
It is designed for new users who may not be familiar with server configuration or AI inference deployment.

**You’ll Learn How To:**

- Prepare your system environment
- Set up SSH, DNS, SSL/TLS, and Hugging Face tokens
- Run automated scripts for Intel® Gaudi® accelerators
- Deploy and test the inference stack on a single node  

---

## Prerequisites
Before starting the deployment, ensure your system meets the following requirements.

### 1. System Requirements
  		
| Requirement | Description |
|--------------|-------------|
| **Operating System** | Ubuntu 22.04 LTS |
| **Access** | Root or sudo privileges |
| **Network** | Internet connection for package installation  |
| **Optional**  |  Intel® Gaudi® AI Accelerator hardware (for GPU workloads)  |
| **HL-SMI Version (hl)**  |  ≥1.21.3  |
| **Firmware Version (fw)**  | 61.0.2.0  |
| **SPI / Preboot Firmware (Gaudi3**)  | ≥1.22.0-fw-61.3.2-sec-3  |
| **Driver Version** |  ≥1.21.3-f063886 |
| **NIC Driver Version**  | ≥1.21.3-94c920f  |
| **Habana Container Runtime** |  ≥ 1.22.1-6  |

You can validate your system configuration using the provided **system check script**, which verifies hardware, drivers, and OS setup.
<placeholder> link for script

---

### 2. SSH Key Setup
SSH keys are required to allow **Ansible** or automation scripts to connect securely to your nodes.

1. **Generate a new SSH key pair:**
    ```bash
    ssh-keygen -t rsa -b 4096
    ```

    - Press '**Enter**' to accept defaults.
    - You can name your key if desired.
    - Leave the password field blank.

2. **Distribute the public key:**

    Copy the contents of your `id_rsa.pub` file to authorized_keys:
    ```bash
    echo "<PUBLIC_KEY_CONTENTS>" >> ~/.ssh/authorized_keys
    ```

3. **Verify access:**

    Test SSH connectivity:
    ```bash
    chmod 600 <path_to_PRIVATE_KEY>
    ssh -i <path_to_PRIVATE_KEY> <USERNAME>@<IP_ADDRESS>
    ```
   
---

### 3. DNS and SSL/TLS Setup

1. **Generate a self-signed certificate:**

    Use OpenSSL to generate a temporary certificate:
    ```bash
    mkdir -p ~/certs && cd ~/certs
    openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes -subj "/CN=api.example.com"
    ```

    This will generate:
    `cert.pem` → certificate
    `key.pem` → private key

2. **Map your DNS to your local IP (only if not registered in DNS):**

    If your domain is not registered in DNS, you can map it manually by editing your /etc/hosts file
    ```bash
    hostname -I   # Get your machine's private IP
    sudo nano /etc/hosts
    ```
 
    Add this line:
    ```bash
    127.0.0.1 api.example.com
    ```

    Save and exit with CTRL+X → Y → Enter.

    **Important:** This manual mapping is only required if your machine’s hostname is not resolvable via DNS.
    If your domain is already managed by a DNS provider, skip this step.

---

### 4. Hugging Face Token Setup
  1. Visit huggingface.com and log in (or create an account).
  2. Go to **Settings → Access** Tokens.
  3. Click “**New Token**”, enter a name, and copy the generated value.
  4. Store it securely — you’ll need it for deployment.

---

## Single Node Deployment Guide
This section explains how to deploy Intel® AI for Enterprise Inference on a single Ubuntu 22.04 server.

**Prerequisites**
- Ubuntu 22.04 server ready
- Root or sudo access

---

### 1. Clone the Repository

```bash
cd ~
git clone https://github.com/opea-project/Enterprise-Inference.git
cd Enterprise-Inference
```

---

### 2. Configure the Setup Files and Environment

Copy preset configuration files for single node deployment:

```bash
cp -f docs/examples/single-node/inference-config.cfg core/inference-config.cfg
cp -f docs/examples/single-node/hosts.yaml core/inventory/hosts.yaml
```

Export your Hugging Face token:

```bash
export HUGGINGFACE_TOKEN=<<Your_Hugging_Face_Token_ID>>
```

---

### 3. Run the Deployment

Run the setup:

```bash
cd core
chmod +x inference-stack-deploy.sh
./inference-stack-deploy.sh --models "1" --cpu-or-gpu "gpu" --hugging-face-token $HUGGINGFACE_TOKEN
```

When prompted, choose option **1) Provision Enterprise Inference Cluster** and confirm **Yes** to start installation.
If using Intel® Gaudi® hardware, make sure firmware and drivers are updated before running this script.

---

### 4. Verify the Deployment

Set environment variables:

```bash
export USER=api-admin
export PASSWORD='changeme!!'
export BASE_URL=https://api.example.com
export KEYCLOAK_REALM=master
export KEYCLOAK_CLIENT_ID=api
export KEYCLOAK_CLIENT_SECRET=$(bash scripts/keycloak-fetch-client-secret.sh api.example.com api-admin 'changeme!!' api | awk -F': ' '/Client secret:/ {print $2}')
```

Get an access token:
```bash
export TOKEN=$(curl -k -X POST $BASE_URL/token \
-H 'Content-Type: application/x-www-form-urlencoded' \
-d "grant_type=client_credentials&client_id=${KEYCLOAK_CLIENT_ID}&client_secret=${KEYCLOAK_CLIENT_SECRET}" | jq -r .access_token)
```

---

### 5. Test the Inference

Run a test query:
```bash
curl -k ${BASE_URL}/Llama-3.1-8B-Instruct/v1/completions \
-X POST \
-d '{"model": "meta-llama/Llama-3.1-8B-Instruct", "prompt": "What is Deep Learning?", "max_tokens": 25, "temperature": 0}' \
-H 'Content-Type: application/json' \
-H "Authorization: Bearer $TOKEN"
```

If successful, the model will return a completion response.

---

## Troubleshooting

This document provides common deployment and runtime issues observed during Intel® AI for Enterprise Inference setup — along with step-by-step resolutions.

https://github.com/cld2labs/GenAIModels/edit/main/enterprise-inference-stack/single-node/troubleshooting.md

---

## Summary

**You’ve successfully:**

- Verified system readiness
- Configured SSH, DNS, and SSL
- Generated your Hugging Face token
- Deployed Intel® AI for Enterprise Inference
- Tested a working model endpoint
