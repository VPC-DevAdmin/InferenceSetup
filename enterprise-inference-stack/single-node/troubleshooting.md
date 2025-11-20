# Troubleshooting Guide

This section provides common deployment and runtime issues observed during Intel® AI for Enterprise Inference setup — along with step-by-step resolutions.

**Issues:**
  1. [Missing Default User](#1-ansible-deployment-failure--missing-default-user)
  2. [Authorization or sudo Password Failure](#2-authorization-or-sudo-password-failure)
  3. [Configuration Mismatch (Wrong Parameters)](#3-configuration-mismatch-wrong-parameters)
  4. [Kubernetes Cluster Not Reachable](#4-kubernetes-cluster-not-reachable)
  5. [Habana Device Plugin CrashLoopBackOff](#5-habana-device-plugin-crashloopbackoff)
  6. [Model pods remain in "Pending" state](#6-model-pods-remain-in-pending-state)
  7. [Models' Output is Garbled and/or Model Pods Failing](#7-models-output-is-garbled-andor-model-pods-failing)
  8. [Model Deployment Failure with Padding-aware scheduling](#8-model-deployment-failure-with-padding-aware-scheduling)
  9. [Inference Stack Deploy Keycloak System Error](#9-inference-stack-deploy-keycloak-system-error)
---

### 1. Ansible Deployment Failure — Missing Default User

TASK [download : Prep_download | Create staging directory on remote node]
fatal: [master1]: FAILED! => {"msg": "chown failed: failed to look up user ubuntu"}


**Cause:**

The default Ansible user "ubuntu" does not exist on your system.

**Fix:**

Many cloud images create the "ubuntu" user by default, but your system may not have it. Edit the inventory file to change the Ansible user name to your user:
```bash
vi inventory/hosts.yaml
```

Update the "ansible_user" with the user that owns Enterprise Inference, in the example below, just "user":

```bash
all:
  hosts:
    master1:
      ansible_connection: local
      ansible_user: user
      ansible_become: true
```

---

### 2. Authorization or sudo Password Failure

Deployment fails with authorization or privilege escalation issues.

**Fix:**

Two options:
1. every time, just prior to executing inference-stack-deploy.sh, execute "sudo echo sudoing" and enter your sudo password. This normally will keep your sudo authorization in effect through the execution of inference-stack-deploy.sh.
2. Add `--ask-become-pass` parameter in the inference-stack-deploy.sh script. Specifically, append this flag after `--become-user=root` in the `ansible-playbook` command of `run_reset_playbook()` and `run_fresh_install_playbook()` (lines 821 and 865). NOTE that this will mean the script will wait for input of your sudo password each time it is run.

---

### 3. Configuration Mismatch (Wrong Parameters)

Deployment fails due to incorrect or missing configuration values.

**Fix:**
Before re-running deployment, verify and update your inference-config.cfg:

```bash
cluster_url=api.example.com
cert_file=~/certs/cert.pem
key_file=~/certs/key.pem
keycloak_client_id=api
keycloak_admin_user=api-admin
keycloak_admin_password=changeme!!
vault_pass_code=place-holder-123
deploy_kubernetes_fresh=on
deploy_ingress_controller=on
deploy_keycloak_apisix=on
deploy_genai_gateway=off
deploy_observability=off
deploy_llm_models=on
deploy_ceph=off
deploy_istio=off
```

---

### 4. Kubernetes Cluster Not Reachable

Deployment shows “cluster not reachable” or kubectl command failures.

**Possible Causes & Fixes:**

  - **Cause:** Sudo authorization is not cached
  
  - **Fix:** Prior to executing inference-stack-deploy.sh, execute any sudo command, such as `sudo echo sudoing`. That will cache your credentials for the time that inference-stack-deploy.sh is executing.

  - **Cause:** Ansible was uninstalled

  - **Fix:** Reinstall manually:

```bash
sudo apt update
sudo apt install -y ansible
```

  - **Cause:** Kubernetes configuration mismatch

  - **Fix:** Ensure `~/.kube/config` exists and the context points to the correct cluster.

---

### 5. Habana Device Plugin CrashLoopBackOff

habana-ai-device-plugin-ds-*  CrashLoopBackOff
ERROR: failed detecting Habana's devices on the system: get device name: no habana devices on the system

**Cause:**
Device plugin unable to detect Gaudi3 PCIe cards.

**Fix:**
Update your Habana device plugin version. Version 1.22.1-6 is recommended.

kubectl set image pod/habana-ai-device-plugin-ds-tjbch \
  habana-ai-device-plugin=vault.habana.ai/docker-k8s-device-plugin/docker-k8s-device-plugin:1.22.1-6

**Verification:**

```bash
kubectl get pods -A
```

Note: Ensure the habana-ai-device-plugin status changes to Running.

Check driver/NIC versions	hl-smi
Confirm runtime version	`dpkg -l
Validate Kubernetes health	kubectl get nodes -o wide
Check device plugin logs	kubectl logs -n habana-ai-operator <device-plugin-pod>

### 6. Model Pods Remain in "Pending" State

Problem: After the inference stack is deployed, model pods remain in the "Pending" state and do not progress to the "Running" state, as shown here:

```bash
user@master1:~/Enterprise-Inference/core$ kubectl get pods
NAME                                          READY   STATUS    RESTARTS   AGE
keycloak-0                                    1/1     Running   0          15m
keycloak-postgresql-0                         1/1     Running   0          15m
vllm-deepkseek-r1-qwen-32b-64b885895f-dh566   0/1     Pending   0          10m
vllm-llama-8b-786d7678ff-6fr6l                0/1     Pending   0          10m
```

This can occur if the habana-ai-operator pod does not identify that the gaudi3 devices are allocatable. To check if this is the reason, execute the following command:

```bash
kubectl describe node master1
```

Look for the the "Capacity" and "Allocatable" sections as below, and ensure that both list the correct number of habana.ai/gaudi3 devices for your hardware.

```bash
Capacity:
  habana.ai/gaudi:    8
Allocatable:
  habana.ai/gaudi:    8
```

If the "Allocatable" section shows zero (0), your pods will remain in the pending state.
To resolve this, execute the following command to restart the operator so it registers the devices:

```bash
kubectl rollout restart ds habana-ai-device-plugin-ds -n habana-ai-operator
```

If the "rollout restart" does not resolve the issue, a system restart often works to fix it.

### 7. Models' Output is Garbled and/or Model Pods Failing

IOMMU passthrough is required for Gaudi 3 on **Ubuntu 24.04.2/22.04.5 with Linux kernel 6.8**, and models can produce garbled output or fail if this setting is not applied. Skip this section if a different OS or kernel version is used.

To enable IOMMU passthrough:
1. Add `GRUB_CMDLINE_LINUX_DEFAULT="iommu=pt intel_iommu=on"` to `/etc/default/grub`.
2. Run sudo update-grub.
3. Reboot the system.

### 8. Model Deployment Failure with Padding-aware scheduling

**Error:** Padding-aware scheduling currently does not work with chunked prefill

**Casue:** This issue occurs when the --use-padding-aware-scheduling flag is enabled while deploying a vLLM model on Habana Gaudi3.
The current vLLM version (v0.9.0.1+Gaudi-1.22.0) does not support using padding-aware scheduling together with chunked prefill.

**Fix:** If your workload doesn’t require padding-aware scheduling, you can disable it to allow deployment to proceed.

Edit your `gaudi3-values.yaml` file. Locate and remove the following flag from the vLLM startup command:
```bash
--use-padding-aware-scheduling
```

Redeploy the vLLM Helm chart:
```bash
helm upgrade --install vllm-llama-8b ./core/helm-charts/vllm \
  --values ./core/helm-charts/vllm/gaudi3-values.yaml
```

Confirm the pod starts successfully:
```bash
kubectl get pods
kubectl logs -f <vllm-pod-name>
```

### 9. Inference Stack Deploy Keycloak System Error

**Error:** TASK \[Deploy Keycloak System\] FAILED! ...  "Failure when executing Helm command ... response status code 429: toomanyrequests: You have reached your unauthenticated pull rate limit."

**Cause:** This error was seen when attempting a redeployment (running inference_stack_deploy.sh, menu "1) Provision Enterprise Inference Cluster") when the Keycloak service is already installed and the inference_config.cfg "deploy_keycloak_apisix"="on".

**Fix:** Update inference_config.cfg to change "deploy_keycloak_apisix=on" to "deploy_keycloak_apisix=off" and rerun inference_stack_deploy.sh.
