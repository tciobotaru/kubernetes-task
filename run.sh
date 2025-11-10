#!/bin/bash

set -e

# Default namespace
NAMESPACE="spring-petclinic"

# Helm chart variables
CHART_DIR="./spring-chart"
RELEASE_NAME="spring-petclinic"
VALUES_FILE="$CHART_DIR/values.yaml"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

# Ensure namespace exists
if ! kubectl get ns "$NAMESPACE" &>/dev/null; then
    log "Creating namespace $NAMESPACE..."
    kubectl create ns "$NAMESPACE"
else
    log "Namespace $NAMESPACE already exists."
fi

# Install or upgrade Helm release
if helm ls -n "$NAMESPACE" | grep "^$RELEASE_NAME" &>/dev/null; then
    log "Upgrading existing Helm release $RELEASE_NAME..."
    helm upgrade "$RELEASE_NAME" "$CHART_DIR" -n "$NAMESPACE" -f "$VALUES_FILE"
else
    log "Installing Helm release $RELEASE_NAME..."
    helm install "$RELEASE_NAME" "$CHART_DIR" -n "$NAMESPACE" -f "$VALUES_FILE"
fi

# Wait a few seconds for pods to appear
sleep 5

# Try to detect deployment labels
DEPLOY_LABEL=$(kubectl get deploy -n "$NAMESPACE" -o jsonpath='{.items[0].metadata.labels.app\.kubernetes\.io/name}' 2>/dev/null || echo "")

# If no deployment or label, fallback to Helm release name
if [[ -z "$DEPLOY_LABEL" ]]; then
    log "No deployments found or label missing, using Helm release name as label: $RELEASE_NAME"
    DEPLOY_LABEL="$RELEASE_NAME"
fi

log "Waiting for pods with label app.kubernetes.io/name=$DEPLOY_LABEL to be ready..."
kubectl wait pods -l "app.kubernetes.io/name=$DEPLOY_LABEL" --for condition=Ready --timeout=300s -n "$NAMESPACE" || {
    log "Some pods may still be starting. Listing all pods for debugging..."
    kubectl get pods -n "$NAMESPACE"
}

log "Deployment completed successfully. Listing all resources in namespace $NAMESPACE..."
kubectl get all -n "$NAMESPACE"

