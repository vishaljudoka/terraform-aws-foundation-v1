# Terraform v2 Migration Notes

This document highlights the deep architectural shifts implemented in the AWS Foundation `v2` codebase, allowing for strict module reusability, native locking, and standardized tagging.

## Core Advancements

1. **S3 Native State Locking (No DynamoDB)**
   - In `v1`, Terraform state locks required a separate DynamoDB table. 
   - AWS Provider `>= 6.0` and Terraform `>= 1.14` support **Native S3 State Locking**. 
   - **Impact**: The `bootstrap/` module has been simplified to strictly provision the S3 Bucket and KMS key. The DynamoDB module and `dynamodb_table` keys in the `.hcl` environment configurations have been permanently retired. The updated wrapper automatically passes `-backend-config="use_lockfile=true"`.

2. **Single Bucket / Prefix Topology**
   - The infrastructure converges all component states into a *single* `dev` or `prod` S3 state bucket. 
   - State isolation is managed exclusively by the wrapper script injecting `key = "v2/\${ENV}/\${REGION}/\${COMPONENT}/terraform.tfstate"`.

3. **Strict Root Backends (`versions.tf` Cleanup)**
   - Prior to `v2`, backend partial blocks resided in `versions.tf`. This pattern has been explicitly retired.
   - **New Standard**: `versions.tf` contains only provider version constraints (`~> 1.14.0`, `~> 6.0`). Backend initialization definitions (`terraform { backend "s3" {} }`) have been centralized and isolated into an explicit `backend.tf` within every root module.

4. **Dynamic Provider Tag Standardizations**
   - We now merge common identifier tags with instance-specific tags natively in the `providers.tf` of every root component:
     ```hcl
     default_tags {
       tags = merge(
         {
           Project   = "terraform-aws-foundation-v2"
           ManagedBy = "Terraform"
         },
         var.tags
       )
     }
     ```

5. **EC2 User Data Encapsulation Sandbox**
   - BASH user data templates (`user_data.sh.tpl`) were previously maintained inside the *component* root. In `v2`, this behavior is strictly encapsulated directly into `modules/ec2/`.
   - The reusable module accepts an `environment` variable and natively renders the template. The component is responsible exclusively for passing upstream variables.
