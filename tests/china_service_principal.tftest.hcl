mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::111111111111:role/test" }
  }
}

variables {
  enabled                       = true
  namespace                     = "eg"
  name                          = "test"
  create_lifecycle_service_role = true
}

run "commercial_partition_uses_standard_principal" {
  command = plan

  override_data {
    target = data.aws_partition.current[0]
    values = {
      partition  = "aws"
      dns_suffix = "amazonaws.com"
    }
  }

  assert {
    condition     = toset(one(data.aws_iam_policy_document.service[0].statement[0].principals).identifiers) == toset(["elasticbeanstalk.amazonaws.com"])
    error_message = "Commercial partition must use elasticbeanstalk.amazonaws.com service principal"
  }
}

run "china_partition_uses_cn_principal" {
  command = plan

  override_data {
    target = data.aws_partition.current[0]
    values = {
      partition  = "aws-cn"
      dns_suffix = "amazonaws.com.cn"
    }
  }

  assert {
    condition     = toset(one(data.aws_iam_policy_document.service[0].statement[0].principals).identifiers) == toset(["elasticbeanstalk.amazonaws.com.cn"])
    error_message = "China partition must use elasticbeanstalk.amazonaws.com.cn service principal"
  }
}

run "govcloud_partition_uses_standard_principal" {
  command = plan

  override_data {
    target = data.aws_partition.current[0]
    values = {
      partition  = "aws-us-gov"
      dns_suffix = "amazonaws.com"
    }
  }

  assert {
    condition     = toset(one(data.aws_iam_policy_document.service[0].statement[0].principals).identifiers) == toset(["elasticbeanstalk.amazonaws.com"])
    error_message = "GovCloud partition must use elasticbeanstalk.amazonaws.com service principal"
  }
}

run "without_lifecycle_service_role_plans_cleanly" {
  command = plan

  variables {
    create_lifecycle_service_role = false
  }

  assert {
    condition     = length(data.aws_iam_policy_document.service) == 0
    error_message = "Service role trust policy document must not be created when create_lifecycle_service_role is false"
  }
}

run "disabled_module_plans_cleanly" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(data.aws_iam_policy_document.service) == 0
    error_message = "Service role trust policy document must not be created when module is disabled"
  }
}
