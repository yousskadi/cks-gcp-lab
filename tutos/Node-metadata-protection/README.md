In this lab, you will learn how to secure Kubernetes applications using Network Policies.

## A mock AWS Metadata Service is running at controlplane:9999:

    The AWS Metadata Service is a service that provides metadata about the EC2 (server) instance on which it is running.
    The mock service is a simple HTTP server that returns a response containing mock EC2 (server) instance metadata.

To get the IP of controlplane, run the following command:
'''bash
        kubectl get node controlplane -o wide
'''
Your tasks are:

    Create a NetworkPolicy to deny egress traffic from the app pod to the AWS Metadata Service at <controlplane-ip>:9999.



#### LAB to secure metadata
application simulate EC2 metadata app/


### Creating a NetworkPolicy to Deny Egress Traffic

Create a NetworkPolicy named deny-metadata in the default namespace that denies egress traffic from the app pod to the AWS Metadata Service running at <controlplane-ip>:9999.

## The NetworkPolicy should:
    • Select the app pod (using appropriate labels).
    • Deny egress traffic to controlplane IP.
    • Allow all other egress traffic.
Use a YAML manifest to create the NetworkPolicy.


## Test
'''bash
    kubectl exec app -- curl -s http://$CP_IP:9999
'''