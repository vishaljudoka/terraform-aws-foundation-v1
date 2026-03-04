# 🏗️ Architecture (v2)

This diagram illustrates the AWS resources provisioned by the `terraform-aws-foundation-v2` repository, utilizing the strict module/component framework.

```mermaid
graph TB
    subgraph AWS ["AWS Cloud (Configurable Region)"]
        direction TB

        subgraph VPC ["VPC: 'vpc-{env}' (Configurable CIDR)"]
            direction TB
            
            subgraph Public_Subnets ["Public Subnets"]
                IGW[Internet Gateway]
                NAT[NAT Gateway]
            end
            
            subgraph Private_Subnets ["Private Subnets"]
                App["EC2 Instance\n(Managed via user_data.sh.tpl)"]
                SSM_EP["VPC Endpoints\n(Ready for SSM)"]
            end
        end

        subgraph External_Services ["External Services"]
            R53["Route53 Zone\n(Configurable domain)"]
            S3_State["S3 Bucket\n(Terraform State)"]
            DDB_Lock["DynamoDB\n(State Locking)"]
        end
    end

    %% Traffic Flow
    Internet((Internet)) -->|HTTP/HTTPS| IGW
    IGW --> Public_Subnets
    
    %% Internal
    App -.->|HTTPS| NAT
    NAT -.-> IGW
    App -.-> SSM_EP

    %% State Management Configs
    Terraform_CLI[Terraform CLI\n(bin/tf Wrapper)] -->|Dynamic State Pulls| S3_State
    Terraform_CLI -->|Locking| DDB_Lock
```

## Component Breakdown

*   **VPC (Foundation)**: Deploys robust network topologies utilizing dynamic `azs`, configurable NAT strategies (`single_nat_gateway` vs HA), and standard tagging.
*   **Networking**:
    *   **Public Subnets**: Provisioned for internet-facing assets and NAT Gateways.
    *   **Private Subnets**: Ideal for Application EC2 servers and backend resources.
*   **Compute (`components/ec2`)**:
    *   Uses a generic `ec2` module that can spin up standardized instances.
    *   Utilizes a `.tpl` template to inject configuration metadata (Environment and Component name, software install scripts) upon boot via User Data.
*   **Security Groups (`components/security_groups`)**:
    *   Provides dynamic ingress/egress bindings for Web servers and databases using pure module iteration.
*   **State Management (`bootstrap/`)**: 
    *   The state tracking is no longer hardcoded into bulky partial `.tf` files. The new `./bin/tf` script dynamically injects backend data, locking components to `environments/{env}/{region}.hcl`.
