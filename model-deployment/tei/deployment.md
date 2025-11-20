# Deploy

## Step 1: Set Environment Variables

```bash
# Export Hugging Face token
export HUGGING_FACE_HUB_TOKEN="your_token_here"

# Set your base URL and API token
export BASE_HOST="your-cluster-url"

#generate keyclock token
export BASE_URL="https://your-cluster-url"
export KEYCLOAK_CLIENT_ID=api
export KEYCLOAK_CLIENT_SECRET="your keyclock client secret"
export TOKEN=$(curl -k -X POST $BASE_URL/token  -H 'Content-Type: application/x-www-form-urlencoded' -d "grant_type=client_credentials&client_id=${KEYCLOAK_CLIENT_ID}&client_secret=${KEYCLOAK_CLIENT_SECRET}" | jq -r .access_token)
```

## Step 2: Deploy bge-base-en-v1.5 Model

```bash
helm upgrade --install vllm-tei ./core/helm-charts/tei \
  --values ./core/helm-charts/tei/gaudi-values.yaml \
  --set EMBEDDING_MODEL_ID="BAAI/bge-base-en-v1.5" \
  --set global.HUGGINGFACEHUB_API_TOKEN="$HUGGING_FACE_HUB_TOKEN" \
  --set tensor_parallel_size=1 \
  --set ingress.enabled=true \
  --set ingress.host="$BASE_HOST" \
  --set ingress.secretname="$BASE_HOST" \
  --force
```

## Step 3: Test the Deployed Model

```bash
curl -k -X POST "${BASE_URL}/bge-base-en-v1.5/v1/embeddings" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"input": "What is Deep Learning?", "normalize": true}'
```

## Parameters

| Parameter                                                 | Description                                                                                           |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `--set LLM_MODEL_ID="BAAI/bge-base-en-v1.5"`              | Defines the target model from **Hugging Face** to deploy.                                             |
| `--set global.HUGGINGFACEHUB_API_TOKEN="..."`             | Authenticates access to gated or private Hugging Face models. Replace with your own secure token.     |
| `--set ingress.enabled=true`                              | Enables Kubernetes **Ingress** to expose the model service externally.                                |
| `--set ingress.host="replace-ingress"`                    | Public hostname or FQDN for the inference endpoint (maps to your Ingress controller IP).              |
| `--set ingress.secretname="replace-secret"`               | Kubernetes **TLS Secret** used for HTTPS termination at the ingress layer.                            |











