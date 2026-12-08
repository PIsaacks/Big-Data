terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

variable "project_id" {
  description = "Your Google Cloud Project ID"
  type        = string
  default     = "YOUR_GCP_PROJECT_ID"
}

provider "google" {
  project = var.project_id
  region  = "us-central1"
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

# Enable required GCP APIs
resource "google_project_service" "appengine" {
  project            = var.project_id
  service            = "appengine.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "cloudbuild" {
  project            = var.project_id
  service            = "cloudbuild.googleapis.com"
  disable_on_destroy = false
}

# Initialize the App Engine application in us-central
resource "google_app_engine_application" "app" {
  project     = var.project_id
  location_id = "us-central"
  depends_on  = [google_project_service.appengine]
}

# Cloud Storage bucket to hold app.zip
resource "google_storage_bucket" "app_bucket" {
  name          = "snake-app-deploy-${random_string.suffix.result}"
  location      = "US"
  force_destroy = true
}

resource "google_storage_bucket_object" "app_zip" {
  name   = "app-${filemd5("../app.zip")}.zip"
  bucket = google_storage_bucket.app_bucket.name
  source = "../app.zip"
}

# Deploy Python 3.12 Flask app to App Engine Standard
resource "google_app_engine_standard_app_version" "v1" {
  project    = var.project_id
  version_id = "v1"
  service    = "default"
  runtime    = "python312"

  entrypoint {
    shell = "gunicorn -b :$PORT app:app"
  }

  deployment {
    zip {
      source_url = "https://storage.googleapis.com/${google_storage_bucket.app_bucket.name}/${google_storage_bucket_object.app_zip.name}"
    }
  }

  handlers {
    url_regex = ".*"
    script {
      script_path = "auto"
    }
  }

  noop_on_destroy           = true
  delete_service_on_destroy = false

  depends_on = [
    google_app_engine_application.app,
    google_project_service.cloudbuild
  ]
}

output "web_app_url" {
  value = "https://${google_app_engine_application.app.default_hostname}"
}
