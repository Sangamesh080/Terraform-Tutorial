Hands-On Project: Terraform & Flask Deployment on AWS
This guide provides a comprehensive set of steps to deploy a Python Flask web application on an Amazon EC2 instance using Terraform.

Prerequisites
Before starting, ensure you have the following installed and configured on your local machine:

AWS Account & Credentials: You must have an active AWS account and your local AWS CLI credentials configured (usually via aws configure).

Terraform: The Terraform CLI must be installed (version 1.0+ recommended).

SSH Key Pair: You must have an existing SSH Key Pair in the AWS region specified in variables.tf. Note: You MUST update the key_name in main.tf from "default" to your actual key pair name.

Project Setup Steps
Step 1: Create the Project Directory
Create a new directory for your project and save the three configuration files (main.tf, variables.tf, outputs.tf) inside it.

mkdir terraform-flask-project
cd terraform-flask-project
# Place the three .tf files here

Step 2: Initialize Terraform
The init command prepares your working directory for use with Terraform by downloading the necessary AWS provider plugin.

terraform init

Step 3: Review the Execution Plan
The plan command creates an execution plan, showing exactly what Terraform will do without making any changes to your cloud environment.

terraform plan

Review the output. You should see a plan to create 3 resources: an EC2 instance, a Security Group, and an AWS AMI data lookup.

Step 4: Apply the Configuration (Deployment)
The apply command executes the changes defined in the plan, provisioning the infrastructure and deploying the application. Type yes when prompted.

terraform apply

This process may take 3-5 minutes as AWS spins up the instance and runs the user_data script (which installs Python and Flask).

Step 5: Access Your Flask Application
Once the terraform apply command completes, Terraform will display the public IP address of your new server, defined in outputs.tf.

Look for the web_app_url output:

Outputs:

web_app_url = "http://[YOUR_PUBLIC_IP_ADDRESS]"

Paste this URL into your web browser. After a short delay (while the server boots and Flask starts), you should see the "Hello from Terraform and Flask!" page, confirming your application is running.

Step 6: Clean Up (Destroy Infrastructure)
IMPORTANT: To avoid incurring unnecessary cloud costs, you must tear down the infrastructure when you are finished. The destroy command removes all resources managed by your Terraform configuration.

terraform destroy

Type yes when prompted. Terraform will terminate the EC2 instance and delete the security group.
