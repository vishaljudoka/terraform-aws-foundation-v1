# Terraform Bootstrap

This root module provisions the required backend infrastructure for Terraform state management:
- **S3 Bucket** (versioned and optionally KMS encrypted) for remote state storage.
- **DynamoDB Table** for state locking to prevent concurrent executions.

## Usage

1. Initialize Terraform:
   ```bash
   terraform init
   ```
2. Review the plan (provide your desired region and bucket name via `-var` or a `.tfvars` file):
   ```bash
   terraform plan -var="aws_region=us-east-1" -var="state_bucket_name=my-tf-state-bucket-unique-123"
   ```
3. Apply the configuration:
   ```bash
   terraform apply -var="aws_region=us-east-1" -var="state_bucket_name=my-tf-state-bucket-unique-123"
   ```
4. Note down the outputs (`s3_bucket_name`, `dynamodb_table_name`).
5. Use `backend.tf.template` as a reference to configure state in your components.

Note: Since this module manages the Terraform state itself, its state is stored *locally*. You should commit the `terraform.tfstate` of this bootstrap module to your version control, or migrate it to its own managed bucket later.
