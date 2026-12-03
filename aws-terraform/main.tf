terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

# IAM role and instance profile required for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name = "snake-eb-ec2-role-${random_string.suffix.result}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eb_web_tier" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "snake-eb-ec2-profile-${random_string.suffix.result}"
  role = aws_iam_role.eb_ec2_role.name
}

# S3 bucket to store your app.zip deployment package
resource "aws_s3_bucket" "app_bucket" {
  bucket        = "snake-app-deploy-${random_string.suffix.result}"
  force_destroy = true
}

resource "aws_s3_object" "app_zip" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "app.zip"
  source = "../app.zip"
  etag   = filemd5("../app.zip")
}

# Elastic Beanstalk Application & Version
resource "aws_elastic_beanstalk_application" "app" {
  name        = "snake-game-${random_string.suffix.result}"
  description = "Python Flask Snake Game"
}

resource "aws_elastic_beanstalk_application_version" "v1" {
  name        = "v1-${substr(filemd5("../app.zip"), 0, 8)}"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_zip.key
}

# Elastic Beanstalk Environment (the live server)
resource "aws_elastic_beanstalk_environment" "env" {
  name                = "snake-dev-${random_string.suffix.result}"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2023 v4.14.4 running Python 3.12"
  version_label       = aws_elastic_beanstalk_application_version.v1.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t3.micro"
  }

  # Tell Elastic Beanstalk to run `app` inside `app.py`
  setting {
    namespace = "aws:elasticbeanstalk:container:python"
    name      = "WSGIPath"
    value     = "app:app"
  }
}

output "web_app_url" {
  value = "http://${aws_elastic_beanstalk_environment.env.cname}"
}
