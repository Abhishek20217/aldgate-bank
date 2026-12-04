terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

resource "aws_sns_topic" "alerts" {
  name         = "aldgate-alerts"
  display_name = "Aldgate Alerts"
}
