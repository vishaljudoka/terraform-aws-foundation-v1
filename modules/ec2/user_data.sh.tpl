#!/bin/bash
# basic user data template for ec2 instances

set -e

# Update packages
yum update -y

# Install standard utilities
yum install -y jq curl wget vim

# Output a standard message into a log
echo "Instance booted successfully with Terraform AWS generic component" > /var/log/tf_boot.log

# Inject dynamic variable if supplied
echo "Environment: ${environment}" >> /var/log/tf_boot.log
echo "Component: ${component}" >> /var/log/tf_boot.log

# Configure a basic MOTD
cat <<EOF > /etc/motd
==============================================
 Welcome to the ${environment} environment!
 Component Name: ${component}
 Managed by Terraform
==============================================
EOF
