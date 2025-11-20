
### Start here: ###
### Get Keycloak Client Secret ###
keycloak-fetch-client-secret.sh api.example.com api-admin 'changeme!!' api
Returns:
Logged in successfully
Client secret: keycloak-client-secret

##### Environment Setup for accessing Models using Curl
                   
#The Keycloak cluster URL was configured during deployment in the cluster_url field
export BASE_URL=https://api.example.com            

#Default is 'master' if not changed
export KEYCLOAK_REALM=master

#The client ID can be found in the Keycloak console and was configured during deployment in the keycloak_client_id field
export KEYCLOAK_CLIENT_ID=api

#The client secret can be obtained from the Keycloak console under the 'Authorization' tab of the client ID
export KEYCLOAK_CLIENT_SECRET=qCVhAr7AmFC225wGwTtl060reeDF5w6G

##### Obtaining the access token
export TOKEN=$(curl -k -X POST $BASE_URL/token  -H 'Content-Type: application/x-www-form-urlencoded' -d "grant_type=client_credentials&client_id=${KEYCLOAK_CLIENT_ID}&client_secret=${KEYCLOAK_CLIENT_SECRET}" | jq -r .access_token)

With the obtained access token, we can proceed to make an Inference API call to the deployed Models.

### Curl Commands ###
curl -k ${BASE_URL}/Llama-3.1-8B-Instruct/v1/completions -X POST -d '{"model": "meta-llama/Llama-3.1-8B-Instruct", "prompt": "What is Deep Learning?", "max_tokens": 50, "temperature": 0, "stop": ["\n"]}' -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN"
curl -k ${BASE_URL}/Mistral-7B-Instruct-v0.3/v1/completions -X POST -d '{"model": "mistralai/Mistral-7B-Instruct-v0.3", "prompt": "[INST] What is Deep Learning? [/INST]", "max_tokens": 25, "temperature": 0}' -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN"
curl -k ${BASE_URL}/Mistral-7B-Instruct-v0.3/v1/completions -X POST \ -d '{"model": "mistralai/Mistral-7B-Instruct-v0.3", "prompt": "[INST] What is Deep Learning? [/INST]",   "max_tokens": 150,   "temperature": 0.7 }' \ -H 'Content-Type: application/json' \ -H "Authorization: Bearer $TOKEN"

curl -k ${BASE_URL}/Llama-3.1-8B-Instruct/v1/completions -X POST -d '{"model": "meta-llama/Llama-3.1-8B-Instruct", "prompt": "What is Deep Learning?", "max_tokens": 50, "temperature": 0, "stop": ["\n"]}' -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN"

curl -k ${BASE_URL}/bge-base-en-v1.5/v1/completions -X POST -d '{"model": "meta-llama/Meta-Llama-3.1-8B-Instruct", "prompt": "What is Deep Learning?", "max_tokens": 25, "temperature": 0}' -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN"

curl -k -X POST "${BASE_URL}/bge-base-en-v1.5/embed" -H "Content-Type: application/json" -H "Authorization: Bearer ${TOKEN}"  -d '{"inputs": ["What is Deep Learning?"]}'

