# 🛡️ Kubernetes RBAC – Node Viewer Service Account

This guide demonstrates how to create a ServiceAccount with read-only access to node metadata through the Kubernetes API using Role-Based Access Control (RBAC).

## 📋 Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Setup Instructions](#setup-instructions)
- [Validation](#validation)
- [Cleanup](#cleanup)
- [Troubleshooting](#troubleshooting)

## Overview

This implementation creates a secure ServiceAccount that can query node information via the Kubernetes API. The setup follows RBAC best practices by:

- Using the principle of least privilege (read-only access)
- Applying proper cluster-scoped permissions for nodes
- Implementing secure authentication via ServiceAccount tokens

## Prerequisites

- Kubernetes cluster (v1.19+)
- `kubectl` configured with cluster admin access
- Basic understanding of Kubernetes RBAC concepts

## Setup Instructions

### 1. Create the ServiceAccount

Create a ServiceAccount named `node-viewer-service` in the `default` namespace:

```bash
kubectl create serviceaccount node-viewer-service
```

This ServiceAccount will be attached to a test pod for API access validation.

### 2. Create the ClusterRole

Define a ClusterRole with read-only permissions for node resources:

```bash
kubectl create clusterrole node-viewer \
  --verb=get,list,watch \
  --resource=nodes
```

**Permissions granted:**
- `get`: Retrieve individual node details
- `list`: List all nodes in the cluster
- `watch`: Monitor node state changes

**Note:** A ClusterRole is required because nodes are cluster-scoped resources.

### 3. Bind the ClusterRole to the ServiceAccount

Create a ClusterRoleBinding to associate the `node-viewer` ClusterRole with the `node-viewer-service` ServiceAccount:

```bash
kubectl create clusterrolebinding node-viewer-binding \
  --clusterrole=node-viewer \
  --serviceaccount=default:node-viewer-service
```

**Important:** A standard RoleBinding cannot grant access to cluster-scoped resources like nodes. A ClusterRoleBinding is mandatory for this use case.

### 4. Deploy a Test Pod

Deploy a pod to test the API access:

```bash
kubectl run api-test-pod \
  --image=curlimages/curl \
  --serviceaccount=node-viewer-service \
  --restart=Never \
  --command -- sleep infinity
```

**Pod configuration:**
- **Image:** `curlimages/curl` (includes curl for API testing)
- **Command:** `sleep infinity` (keeps pod running)
- **ServiceAccount:** `node-viewer-service`
- **Restart Policy:** `Never`

## Validation

### Test API Access

Execute the following command to query the Kubernetes API from inside the pod:

```bash
kubectl exec -it api-test-pod -- sh -c '
  TOKEN=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
  CA_CERT=/var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  curl --cacert $CA_CERT \
    -H "Authorization: Bearer $TOKEN" \
    https://kubernetes.default.svc/api/v1/nodes
'
```

**How it works:**

1. **Authentication:** The ServiceAccount token mounted at `/var/run/secrets/kubernetes.io/serviceaccount/token` is used as a Bearer token
2. **Encryption:** The CA certificate ensures secure HTTPS communication with the API server
3. **Authorization:** RBAC permissions grant the ServiceAccount read access to nodes

### Expected Output

If configured correctly, you should receive a JSON response containing the list of nodes in your cluster:

```json
{
  "kind": "NodeList",
  "apiVersion": "v1",
  "items": [
    {
      "metadata": {
        "name": "node-1",
        ...
      },
      "spec": { ... },
      "status": { ... }
    }
  ]
}
```

## Cleanup

Remove all resources created during this demonstration:

```bash
# Delete the test pod
kubectl delete pod api-test-pod

# Delete the ClusterRoleBinding
kubectl delete clusterrolebinding node-viewer-binding

# Delete the ClusterRole
kubectl delete clusterrole node-viewer

# Delete the ServiceAccount
kubectl delete serviceaccount node-viewer-service
```

Your cluster is now restored to its original state.

## Troubleshooting

### Common Issues

**403 Forbidden Error**

If you receive a 403 error, verify:
- The ClusterRoleBinding exists and references the correct ServiceAccount
- The ServiceAccount name matches in both the binding and pod specification
- The ClusterRole has the required verbs (`get`, `list`, `watch`)

**Connection Refused**

Check that:
- The Kubernetes API server is accessible from within the cluster
- The pod is running: `kubectl get pod api-test-pod`
- Network policies aren't blocking API server access

**Token Not Found**

Ensure:
- Kubernetes automatically mounts ServiceAccount tokens (default behavior in most clusters)
- The ServiceAccount exists in the same namespace as the pod

### Verification Commands

```bash
# Check if ServiceAccount exists
kubectl get serviceaccount node-viewer-service

# Verify ClusterRole permissions
kubectl describe clusterrole node-viewer

# Check ClusterRoleBinding
kubectl describe clusterrolebinding node-viewer-binding

# View pod status
kubectl get pod api-test-pod
kubectl describe pod api-test-pod
```

## Additional Resources

- [Kubernetes RBAC Documentation](https://kubernetes.io/docs/reference/access-authn-authz/rbac/)
- [ServiceAccounts](https://kubernetes.io/docs/concepts/security/service-accounts/)
- [Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/)

## License

This guide is provided as-is for educational purposes.
