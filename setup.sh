#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="demo"
NAMESPACE="demo"
RELEASE_NAME="demo"
IMAGE_REPO="my-service"
IMAGE_TAG="1.0"
IMAGE_FULL="${IMAGE_REPO}:${IMAGE_TAG}"

# Resolve repo root regardless of where the script is invoked from
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> 1. Checking kind cluster '${CLUSTER_NAME}'..."
if kind get clusters | grep -qx "${CLUSTER_NAME}"; then
  echo "    Cluster '${CLUSTER_NAME}' already exists. Reusing it."
else
  echo "    Creating kind cluster '${CLUSTER_NAME}' with ingress port mappings..."
  cat <<EOF | kind create cluster --name "${CLUSTER_NAME}" --image kindest/node:v1.31.4 --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
    kubeadmConfigPatches:
      - |
        kind: InitConfiguration
        nodeRegistration:
          kubeletExtraArgs:
            node-labels: "ingress-ready=true"
    extraPortMappings:
      - containerPort: 80
        hostPort: 80
        protocol: TCP
      - containerPort: 443
        hostPort: 443
        protocol: TCP
EOF
fi

kubectl config use-context "kind-${CLUSTER_NAME}" >/dev/null

echo "==> 2. Installing/upgrading ingress-nginx controller..."
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx >/dev/null 2>&1 || true
helm repo update ingress-nginx >/dev/null

helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.hostPort.enabled=true \
  --set controller.service.type=NodePort \
  --set controller.watchIngressWithoutClass=true \
  --set-string controller.nodeSelector."ingress-ready"=true \
  --set-string controller.admissionWebhooks.patch.nodeSelector."ingress-ready"=true \
  --set-string defaultBackend.nodeSelector."ingress-ready"=true \
  --wait \
  --timeout 180s

echo "==> 3. Building Docker image '${IMAGE_FULL}' and loading into kind..."
docker build -t "${IMAGE_FULL}" "${SCRIPT_DIR}/service"
kind load docker-image "${IMAGE_FULL}" --name "${CLUSTER_NAME}"

echo "==> 4. Deploying Helm release '${RELEASE_NAME}' into namespace '${NAMESPACE}'..."
helm upgrade --install "${RELEASE_NAME}" "${SCRIPT_DIR}/chart" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  --set image.repository="${IMAGE_REPO}" \
  --set image.tag="${IMAGE_TAG}" \
  --wait \
  --timeout 120s

echo "==> 5. Verifying rollout status..."
kubectl rollout status deployment -n "${NAMESPACE}" --timeout=90s

echo "==> Setup complete! Service is ready at http://demo.local"
