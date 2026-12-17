# Azure Three-Tier Infrastructure with AIOps Alerting

A three-tier web architecture on Microsoft Azure, built entirely with Terraform and deployed through a GitHub Actions pipeline. When a monitoring alert fires, an Azure Function sends the alert to Azure OpenAI and posts a plain-English root-cause summary to Slack.

## Architecture

```mermaid
flowchart LR
    User((Internet)) -->|HTTP 80| Web[Web VM<br/>nginx<br/>snet-web]
    Web -->|8080| App[App VM<br/>snet-app]
    App -->|1433| DB[(Azure SQL<br/>snet-db)]
    Web -. CPU metric .-> Alert[Azure Monitor<br/>CPU > 80% for 5 min]
    Alert --> Email[Email]
    Alert -->|webhook| Func[Azure Function<br/>Python, Flex Consumption]
    Func --> AI[Azure OpenAI<br/>gpt-4.1-mini]
    Func --> Slack[Slack #alerts]
```

## What's inside

| Layer | Resources |
|---|---|
| Network | VNet `10.0.0.0/16` with three subnets: web, app, database |
| Security | Network Security Groups per tier. Internet reaches only the web tier, only web reaches app, only app reaches the database |
| Compute | Ubuntu 22.04 VMs for web (nginx) and app tiers |
| Data | Azure SQL Database |
| Monitoring | Log Analytics workspace, action group (email + webhook), CPU metric alert |
| AIOps | Azure Function (Python 3.12, Flex Consumption) + Azure OpenAI, posting summaries to Slack |
| State | Terraform remote state in Azure Storage |

## CI/CD pipeline

`.github/workflows/terraform.yml` runs on every push and pull request to `main`:

1. `terraform fmt -check`: code style
2. `terraform init`: connects to the remote state in Azure Storage
3. `terraform validate`: syntax and config check
4. `terraform plan`: shows what will change
5. `terraform apply`: **only on push to `main`**, never on pull requests

The pipeline logs into Azure with a service principal. All credentials are stored as GitHub Actions secrets, never in the code.

## How the AIOps flow works

1. The web VM's CPU stays above 80% for 5 minutes.
2. Azure Monitor fires the alert and calls the action group.
3. The action group emails me and calls the Azure Function's webhook (common alert schema).
4. The Function sends the alert details to Azure OpenAI and asks for a short summary: what happened, the likely cause, what to check first.
5. The summary is posted to a Slack channel.

## Screenshots

**AI alert summary in Slack**
![Slack AI summary](images/slack-summary.png)

**Pipeline run: format, validate, plan, apply**
![Green pipeline](images/pipeline-green.png)

**Web tier live**
![Web page](images/web-page.png)

**Azure resources**
![Resource group](images/resource-group.png)

## Project structure

```
├── .github/workflows/terraform.yml   # CI/CD pipeline
├── providers.tf                      # Azure provider + remote state backend
├── main.tf                           # Resource group
├── network.tf                        # VNet and subnets
├── security.tf                       # Network Security Groups
├── database.tf                       # Azure SQL
├── web.tf                            # Web tier VM + public IP
├── app.tf                            # App tier VM (private only)
├── monitoring.tf                     # Log Analytics, alerts, action group
├── aiops.tf                          # Azure OpenAI + Function App
├── variables.tf                      # Input variables (secrets marked sensitive)
└── function/function_app.py          # AIOps Function code
```

## Running it yourself

Prerequisites: Azure CLI, Terraform, an Azure subscription.

```bash
az login
terraform init
terraform plan
terraform apply
```

Secrets go in a local `terraform.tfvars` file, which is git-ignored:

```hcl
sql_admin_password   = "..."
vm_admin_password    = "..."
slack_webhook_url    = "..."
function_webhook_url = "..."
```

## Challenges and what I learned

- **VM size unavailable in region:** `Standard_B1s` and `B2s` were restricted in Central India for my subscription. I used `az vm list-skus` to find available sizes and switched to `Standard_B2ats_v2`.
- **Unwanted VM replacement:** Windows and Linux line endings made Terraform see the VM startup script (`custom_data`) as changed, which would rebuild the VMs. I caught it in the plan and added `lifecycle { ignore_changes = [custom_data] }`.
- **Hosting plan retirement:** the Linux Consumption plan for Functions is being retired, so I moved the Function to the newer Flex Consumption plan.
- **Bringing manual resources under Terraform:** the OpenAI and Function resources were first created with the CLI. I used Terraform `import` blocks to adopt them without recreating anything.

## Next improvements

- SSH keys instead of password login on VMs
- HTTPS with a load balancer or Application Gateway in front of the web tier
- Federated (OIDC) login for GitHub Actions instead of a client secret
- Managed identity for the Function instead of an API key
- A real application on the app tier (currently a placeholder service)
