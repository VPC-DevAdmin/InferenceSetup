# Intel® AI for Enterprise Inference — Model Deployment User Guide

## Table of Contents

  1. [Overview](#1-overview)
  2. [Environment Prerequisites](#2-environment-prerequisites)
  3. [Deployment Workflow](#3-deployment-workflow)
  4. [Post-Deployment Validation](#4-post-deployment-validation)

## 1. Overview

This guide outlines the standard procedure for deploying Large Language Models (LLMs) — such as Llama, Mistral, or DeepSeek — on a GPU-based Enterprise Inference Cluster using the inference-stack-deploy.sh script.

The Intel AI for Enterprise Inference Stack automates deployment, configuration, and integration of model-serving workloads within Kubernetes environments powered by Habana® or NVIDIA® GPUs.

## 2. Environment Prerequisites

- Host System	Control plane or master node with access to the inference stack
- Script Path	`~/Enterprise-Inference/core/inference-stack-deploy.sh`
- Cluster Access	Existing or newly provisioned Kubernetes cluster
- Certificates	Valid cluster certificate `(cert.pem)` and private key `(key.pem)`
- Hugging Face Token	Required for downloading models from Hugging Face

## 3. Deployment Workflow

**Deployment Script:** inference-stack-deploy.sh

**Step 1: Run the Deployment Script**

```bash
./inference-stack-deploy.sh --cpu-or-gpu "gaudi3"
```

**Step 2:** Main Menu
```bash
The script provides the following options:

1) Provision Enterprise Inference Cluster
2) Decommission Existing Cluster
3) Update Deployed Inference Cluster
```

> Select: **3** – Update Deployed Inference Cluster

**Step 3:** Choose Update Action
```bash
1) Manage Worker Nodes
2) Manage LLM Models
```

> Select: **2** – Manage LLM Models

**Step 4:** Manage LLM Models
```bash
1) Deploy Model
2) Undeploy Model
3) List Installed Models
4) Deploy Model from Hugging Face
5) Remove Model using deployment name
```

> Select: **1** – Deploy Model
> (Use Option 4 if the model is not available locally.)

**Step 5:** Environment Initialization

The script automatically verifies configurations and initializes the environment:
```bash
Configuration file found, setting vars!
Metadata configuration file found, setting vars!
Vault password is set.
```
```bash
Component Setup Summary:

Proceeding with setup of Fresh Kubernetes cluster: no
Proceeding with setup of Habana AI Operator: yes
Proceeding with setup of Ingress Controller: no
Proceeding with setup of Keycloak: no
Proceeding with setup of Apisix: no
Proceeding with setup of GenAI Gateway: no
Proceeding with setup of Observability: no
Proceeding with setup of Ceph cluster: no
```
**Step 6:** Ceph and Istio Confirmation

The script prompts:
```bash
Do you want to proceed with uninstalling Ceph cluster? (yes/no): no
Proceeding with the setup of Istio: no
NRI CPU Balloon Policy disabled for GPU deployment
```
**Step 7:** Provide Hugging Face Token
```bash
Enter the token for Huggingface: ********************
```

This token authenticates model access from Hugging Face.

**Step 8:** Select Model to Deploy
```bash
Available GPU models:

1. llama-8b
2. llama-70b
3. codellama-34b
4. mixtral-8x-7b
5. mistral-7b
6. tei
7. tei-rerank
8. falcon3-7b
9. deepseek-r1-distill-qwen-32b
10. deepseek-r1-distill-llama8b
11. llama3-405b
12. llama-3-3-70b
```

Example input:

> Enter numbers of models to deploy/remove (comma-separated): 5


In this case, mistral-7b will be deployed.

**Step 9:** Confirm Deployment
NOTICE: You are initiating a model deployment. This will create the required services.
Do you wish to continue? (y/n)


> Type y to proceed.

**Once confirmed:**

The model is deployed automatically to the inference cluster.

All required Kubernetes Pods, Services, and Endpoints are created.

GPU acceleration via the Habana AI Operator (or alternate runtime) is configured.

## 4. Post-Deployment Validation

**Check pod status:**

```bash
kubectl get pods
```
<img width="1138" height="172" alt="image" src="https://github.com/user-attachments/assets/9926d631-1886-405f-a19a-b7e149cb0685" />

**List all APISIX route resources**

```bash
kubectl get apisixroutes
```
<img width="1072" height="137" alt="image" src="https://github.com/user-attachments/assets/de13a218-4ffa-4d3e-8d33-7e13f11838ac" />

**Access deployed model:**

```bash
##### Environment Setup for accessing Models using Curl using example url, user, and password
export USER=api-admin
export PASSWORD='changeme!!'
export BASE_URL=https://api.example.com
export KEYCLOAK_REALM=master
export KEYCLOAK_CLIENT_ID=api
export KEYCLOAK_CLIENT_SECRET=$(bash scripts/keycloak-fetch-client-secret.sh api.example.com api-admin 'changeme!!' api | awk -F': ' '/Client secret:/ {print $2}') 

#Obtaining the access token
export TOKEN=$(curl -k -X POST $BASE_URL/token  -H 'Content-Type: application/x-www-form-urlencoded' -d "grant_type=client_credentials&client_id=${KEYCLOAK_CLIENT_ID}&client_secret=${KEYCLOAK_CLIENT_SECRET}" | jq -r .access_token)

With the obtained access token, we can proceed to make an Inference API call to the deployed Models.
```

Run a sample inference request:
```bash
curl -k ${BASE_URL}/Llama-3.1-8B-Instruct/v1/completions -X POST -d '{"model": "meta-llama/Llama-3.1-8B-Instruct", "prompt": "What is Deep Learning?", "max_tokens": 25, "temperature": 0}' -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN"
```
<img width="1895" height="112" alt="image" src="https://github.com/user-attachments/assets/8f3d3576-a244-49ae-8430-3e794b7599f3" />

