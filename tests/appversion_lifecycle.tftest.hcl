mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }
}

variables {
  enabled   = true
  namespace = "eg"
  name      = "test"
}

run "create_lifecycle_service_role_plans_with_unknown_arn" {
  command = plan

  variables {
    create_lifecycle_service_role = true
  }

  assert {
    condition     = length(aws_elastic_beanstalk_application.default[0].appversion_lifecycle) == 1
    error_message = "appversion_lifecycle block should be planned cleanly when create_lifecycle_service_role is true even before aws_iam_role.default[0].arn is known"
  }
}

run "external_lifecycle_service_role_arn" {
  command = plan

  variables {
    create_lifecycle_service_role         = false
    appversion_lifecycle_service_role_arn = "arn:aws:iam::111122223333:role/eb-lifecycle"
  }

  assert {
    condition     = one(aws_elastic_beanstalk_application.default[0].appversion_lifecycle).service_role == "arn:aws:iam::111122223333:role/eb-lifecycle"
    error_message = "External appversion_lifecycle_service_role_arn should populate service_role"
  }
}

run "omits_appversion_lifecycle_when_unconfigured" {
  command = plan

  variables {
    create_lifecycle_service_role         = false
    appversion_lifecycle_service_role_arn = ""
  }

  assert {
    condition     = length(aws_elastic_beanstalk_application.default[0].appversion_lifecycle) == 0
    error_message = "appversion_lifecycle should be omitted when neither role creation nor an existing ARN is provided"
  }
}

run "disabled_module_plans_cleanly" {
  command = plan

  variables {
    enabled                       = false
    create_lifecycle_service_role = true
  }
}
