# Auto-generated Ansible inventory by Terraform
# DO NOT EDIT MANUALLY - Changes will be overwritten

[master]
cks-master ansible_host=${master_ip} ansible_user=${ansible_user}

[worker]
cks-worker ansible_host=${worker_ip} ansible_user=${ansible_user}

[k8s_cluster:children]
master
worker

[k8s_cluster:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
ansible_python_interpreter=/usr/bin/python3
