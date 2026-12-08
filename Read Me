# Flask Snake Arcade & Multi-Cloud Terraform Deployment

A web-based Snake arcade game built with Python and Flask—featuring score tracking, a leaderboard, and progression tier badges (**Egg**, **Hatchling**, **Viper**, **Cobra**, and **Dragon**)—paired with Infrastructure-as-Code (IaC) configurations to deploy the application across **Microsoft Azure**, **AWS**, and **Google Cloud Platform (GCP)** using **Terraform**.

---

## Project Structure

```text
.
├── app.py                  # Main Flask web application
├── requirements.txt        # Python dependencies (Flask, Gunicorn)
├── templates/              # HTML templates
├── static/                 # Frontend JavaScript, CSS, and game assets
├── aws-terraform/          # Terraform configuration for AWS Elastic Beanstalk
│   └── main.tf
├── gcp-terraform/          # Terraform configuration for GCP App Engine
│   └── main.tf
└── README.md
```

---

## Prerequisites

- **Python 3.12+**
- **Terraform 1.5+**
- **Cloud CLIs** (depending on target provider):
  - Azure CLI (`az`)
  - AWS CLI (`aws`)
  - Google Cloud SDK (`gcloud`)

---

## Running Locally

1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

2. **Start the Flask server:**
   ```bash
   python app.py
   ```
   *(Or run with Gunicorn: `gunicorn -b 127.0.0.1:5000 app:app`)*

3. **Open in browser:**
   Navigate to `http://127.0.0.1:5000`.

---

## Packaging the Application

Before deploying to AWS or GCP with Terraform, bundle the application files into `app.zip` in the project root directory:

```bash
rm -f app.zip && zip -r app.zip app.py requirements.txt templates static
```

---

## Cloud Deployments (Terraform)

### 1. Microsoft Azure (App Service)
Provisions an Azure Resource Group, Linux App Service Plan, and Python Web App running Gunicorn.
```bash
az login
terraform init
terraform apply
```

### 2. Amazon Web Services (Elastic Beanstalk)
Provisions an S3 deployment bucket, IAM EC2 role/instance profile, and an Elastic Beanstalk Python 3.12 environment (`t3.micro`) in `us-east-1`.
```bash
aws configure
cd aws-terraform
terraform init
terraform apply
```
*(Note: Requires IAM, S3, and Elastic Beanstalk permissions without restrictive AWS Organizations Service Control Policies.)*

### 3. Google Cloud Platform (App Engine Standard)
Enables App Engine and Cloud Build APIs, uploads `app.zip` to a Cloud Storage bucket, and deploys a Python 3.12 App Engine service in `us-central`.

1. Update `project_id` in `gcp-terraform/main.tf` with your GCP Project ID.
2. Authenticate and apply:
   ```bash
   gcloud auth application-default login
   cd gcp-terraform
   terraform init
   terraform apply
   ```

---

## Teardown

To remove provisioned cloud resources and avoid ongoing charges, run `terraform destroy` inside the respective provider directory:

```bash
terraform destroy
```
