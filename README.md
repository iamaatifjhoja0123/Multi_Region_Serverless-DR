# 🌍 Multi-Region Serverless Disaster Recovery (DR) Automation

![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Python](https://img.shields.io/badge/python-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)
![Chaos Engineering](https://img.shields.io/badge/Chaos_Engineering-High_Availability-success?style=for-the-badge)

> An enterprise-grade, fully automated disaster recovery architecture deployed across multiple AWS regions using Terraform. Features active-active database replication, zero-downtime DNS failover, and automated Chaos Engineering benchmarking.

---

## 🏗️ Architecture Diagram

![Enterprise DR Architecture](./diagram.png)

---

## 🚀 Key Features

*   **Active-Active Data Layer:** DynamoDB Global Tables with bidirectional replication (<100ms latency) and Point-In-Time Recovery (PITR) across `us-east-1` and `eu-west-1`.
*   **Zero-Downtime Failover:** AWS Route 53 Health Checks automatically detect regional anomalies and seamlessly reroute global traffic.
*   **Infrastructure as Code (IaC):** Modular, highly reusable Terraform design implementing strict provider aliasing for multi-region deployments.
*   **Chaos Engineering:** AWS Fault Injection Simulator (FIS) templates to deliberately inject `500 Internal Server Errors` and validate system resilience.
*   **Automated RTO/RPO Benchmarking:** A custom multi-threaded Python script that continuously probes endpoints during chaos tests to calculate exact Recovery Time Objective (RTO) and Recovery Point Objective (RPO), outputting a formatted Markdown report.

---

## 🛠️ Technology Stack

| Category | Tools & Services |
| :--- | :--- |
| **Compute & API** | AWS Lambda (Python 3.12), Amazon API Gateway (HTTP v2) |
| **Database** | Amazon DynamoDB (Global Tables, Streams) |
| **Networking** | AWS Route 53, Custom Domains, HTTPS Health Checks |
| **Chaos & Metrics** | AWS Fault Injection Simulator (FIS), AWS CloudWatch |
| **IaC & Automation** | HashiCorp Terraform, Boto3, Python |

---

## 📁 Repository Structure

```text
multi-region-serverless-dr/
├── chaos/
│   └── fis_experiment_template.json      # Failure injection configuration
├── scripts/
│   ├── failover_benchmark.py             # Continuous ping & RTO/RPO calculator
│   └── requirements.txt                  
├── terraform/
│   ├── environments/prod/                # Main deployment environment
│   └── modules/
│       ├── dynamodb_global/              # Stateful layer module
│       ├── route53_arc/                  # Traffic routing module
│       └── serverless_app/               # Stateless compute module
├── diagram.png                           # Architecture Visualization
└── README.md


⚙️ Deployment Instructions
1. Prerequisites
Terraform (v1.5+)

AWS CLI configured with Administrator credentials

Python 3.10+

A registered domain in AWS Route 53 (update terraform.tfvars accordingly).

2. Provision Infrastructure
Initialize and apply the Terraform configuration to deploy across both regions:

Bash
cd terraform/environments/prod
terraform init
terraform plan
terraform apply -auto-approve
3. Extract Global Endpoint
Once deployed, Terraform will output the global_dns_url. Update this URL in scripts/failover_benchmark.py.

### 🌪️ Chaos Testing & Benchmarking
The standout feature of this project is the automated failover benchmarking.

Start the Prober:
Open a terminal and start the continuous health check script:

Bash
pip install -r scripts/requirements.txt
python scripts/failover_benchmark.py
Inject the Failure (Chaos):
In a separate terminal, trigger the AWS FIS experiment (or manually throttle the primary Lambda concurrency to 0) to simulate a complete us-east-1 outage.

Observe the Magic:
The Python script will detect the dropped packets, log the downtime, and automatically generate a DR_Report.md once traffic is restored in eu-west-1.

📄 Sample Output (DR_Report.md)
RTO (Recovery Time Objective): 42.15 seconds

RPO (Recovery Point Objective): 18.0 ms

Status: 🟢 Traffic successfully shifted to eu-west-1