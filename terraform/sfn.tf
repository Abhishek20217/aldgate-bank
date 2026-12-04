# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform
resource "aws_sfn_state_machine" "pipeline" {
  definition = jsonencode({
    QueryLanguage = "JSONPath"
    StartAt       = "Bronze"
    States = {
      Bronze = {
        Catch = [{
          ErrorEquals = ["States.ALL"]
          Next        = "NotifyFailure"
          ResultPath  = "$.error"
        }]
        Next = "Silver"
        Parameters = {
          JobName = "aldgate-bronze"
        }
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Type     = "Task"
      }
      Gold = {
        Catch = [{
          ErrorEquals = ["States.ALL"]
          Next        = "NotifyFailure"
          ResultPath  = "$.error"
        }]
        End = true
        Parameters = {
          JobName = "aldgate-gold-nb"
        }
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Type     = "Task"
      }
      NotifyFailure = {
        Next = "PipelineFailed"
        Parameters = {
          "Message.$" = "$.error.Cause"
          Subject     = "Aldgate pipeline failed"
          TopicArn    = "arn:aws:sns:eu-north-1:<ACCOUNT_ID>:aldgate-alerts"
        }
        Resource = "arn:aws:states:::sns:publish"
        Type     = "Task"
      }
      PipelineFailed = {
        Type = "Fail"
      }
      Silver = {
        Catch = [{
          ErrorEquals = ["States.ALL"]
          Next        = "NotifyFailure"
          ResultPath  = "$.error"
        }]
        Next = "Gold"
        Parameters = {
          JobName = "aldgate-silver"
        }
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Type     = "Task"
      }
    }
  })
  name                      = "aldgate-pipeline"
  publish                   = false
  region                    = "eu-north-1"
  role_arn                  = "arn:aws:iam::<ACCOUNT_ID>:role/service-role/StepFunctions-aldgate-pipeline-role-oxu8sw22v"
  tags                      = {}
  type                      = "STANDARD"
  tracing_configuration {
    enabled = false
  }
}
