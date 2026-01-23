from http.server import BaseHTTPRequestHandler, HTTPServer
import json

data = {
    "accountId": "123456789012",
    "architecture": "x86_64",
    "availabilityZone": "us-east-1a",
    "billingProducts": None,
    "devpayProductCodes": None,
    "marketplaceProductCodes": None,
    "imageId": "ami-0abcdef1234567890",
    "instanceId": "i-0abcdef1234567890",
    "instanceType": "t2.micro",
    "kernelId": None,
    "pendingTime": "2024-09-26T14:18:43Z",
    "privateIp": "192.168.1.1",
    "ramdiskId": None,
    "region": "us-east-1",
    "version": "2017-09-30",
    "availabilityZoneId": "use1-az2",
    "instanceLifecycle": "on-demand",
    "localHostname": "ip-192-168-1-1.ec2.internal",
    "localIpv4": "192.168.1.1",
    "mac": "02:7b:64:0e:59:7a",
    "networkInterfaces": [
        {
            "mac": "02:7b:64:0e:59:7a",
            "ownerId": "123456789012",
            "deviceNumber": 0,
            "interfaceId": "eni-1234abcd",
            "subnetId": "subnet-1234abcd",
            "vpcId": "vpc-1234abcd",
            "securityGroups": [{"groupId": "sg-1234abcd", "groupName": "default"}],
            "ipv4Addresses": ["192.168.1.1"],
        }
    ],
    "iam": {
        "info": {
            "instanceProfileArn": "arn:aws:iam::123456789012:instance-profile/my-instance-profile",
            "instanceProfileId": "AIPAJOIG4WLEF42WPZ5DG",
        },
        "securityCredentials": {
            "roleName": {
                "AccessKeyId": "ASIA...",
                "SecretAccessKey": "Secret...",
                "Token": "Token...",
                "Expiration": "2024-09-26T18:18:43Z",
            }
        },
    },
    "tags": {"Name": "MyInstance", "Environment": "Development"},
}


class SimpleRequestHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        # Prepare response data
        response_data = data  # This creates a set, not JSON. Converting it to a list.

        # Send response status code
        self.send_response(200)

        # Send headers
        self.send_header("Content-type", "application/json")
        self.end_headers()

        # Convert set to list and then to JSON
        response_json = json.dumps(response_data)

        # Write response
        self.wfile.write(response_json.encode("utf-8"))


def run(server_class=HTTPServer, handler_class=SimpleRequestHandler, port=9999):
    server_address = ("", port)
    httpd = server_class(server_address, handler_class)
    print(f"Server running on port {port}...")
    httpd.serve_forever()


if __name__ == "__main__":
    run()