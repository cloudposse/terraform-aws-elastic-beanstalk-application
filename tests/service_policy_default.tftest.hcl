mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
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

run "defaults_to_managed_updates_service_policy" {
  command = plan

  assert {
    condition     = aws_iam_role_policy_attachment.service[0].policy_arn == "arn:aws:iam::aws:policy/AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy"
    error_message = "prefer_legacy_service_policy should default to false and attach AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy"
  }
}

run "legacy_service_policy_override_still_works" {
  command = plan

  variables {
    prefer_legacy_service_policy = true
  }

  assert {
    condition     = aws_iam_role_policy_attachment.service[0].policy_arn == "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkService"
    error_message = "Explicit prefer_legacy_service_policy = true should attach AWSElasticBeanstalkService"
  }
}
