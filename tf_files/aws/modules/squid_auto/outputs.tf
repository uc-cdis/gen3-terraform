output "squid_auto-name" {
  value = aws_autoscaling_group.squid_auto.name
}

output "squid_refresh_schedule_arn" {
  value = var.squid_refresh_enabled ? aws_scheduler_schedule.squid_refresh[0].arn : ""
}
