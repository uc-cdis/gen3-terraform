# Weekly rotation of the squid ASG onto the latest golden AMI.
#
# The launch template's image_id is "resolve:ssm:<golden AMI parameter>", which
# EC2 resolves every time an instance launches. A scheduled instance refresh
# therefore replaces every squid node with one built from whatever AMI the
# parameter points at that day; no terraform apply is needed when the AMI moves.
#
# skip_matching must stay false: the launch template version never changes
# between AMI releases, so matching would skip every instance.

data "aws_iam_policy_document" "squid_refresh_assume" {
  count = var.squid_refresh_enabled ? 1 : 0

  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["scheduler.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_iam_role" "squid_refresh" {
  count              = var.squid_refresh_enabled ? 1 : 0
  name               = "${var.env_squid_name}_refresh"
  assume_role_policy = data.aws_iam_policy_document.squid_refresh_assume[0].json
}

data "aws_iam_policy_document" "squid_refresh" {
  count = var.squid_refresh_enabled ? 1 : 0

  statement {
    actions   = ["autoscaling:StartInstanceRefresh"]
    resources = [aws_autoscaling_group.squid_auto.arn]
  }
}

resource "aws_iam_role_policy" "squid_refresh" {
  count  = var.squid_refresh_enabled ? 1 : 0
  name   = "${var.env_squid_name}_refresh"
  role   = aws_iam_role.squid_refresh[0].id
  policy = data.aws_iam_policy_document.squid_refresh[0].json
}

resource "aws_scheduler_schedule" "squid_refresh" {
  count       = var.squid_refresh_enabled ? 1 : 0
  name        = "${var.env_squid_name}-weekly-refresh"
  description = "Weekly instance refresh of ${aws_autoscaling_group.squid_auto.name} onto the latest golden AMI"

  schedule_expression          = var.squid_refresh_schedule
  schedule_expression_timezone = var.squid_refresh_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:autoscaling:startInstanceRefresh"
    role_arn = aws_iam_role.squid_refresh[0].arn

    input = jsonencode({
      AutoScalingGroupName = aws_autoscaling_group.squid_auto.name
      Strategy             = "Rolling"
      Preferences = {
        # Launch the replacement before terminating the old node, one at a time.
        MinHealthyPercentage = 100
        MaxHealthyPercentage = 200
        # Bootstrap clones cloud-automation and starts the squid container; give
        # it time before the next node is replaced.
        InstanceWarmup = var.squid_refresh_instance_warmup
        SkipMatching   = false
      }
    })

    retry_policy {
      maximum_retry_attempts = 0
    }
  }
}
