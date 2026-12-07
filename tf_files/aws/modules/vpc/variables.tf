# id of AWS account that owns the public AMI's
variable "ami_account_id" {
  default = "099720109477"
}

variable "vpc_name" {}

variable "vpc_cidr_block" {
  default = "172.24.17.0/20"
}

variable "secondary_cidr_block" {
  default = ""
}

variable "vpc_flow_logs" {
  default = false
}

variable "vpc_flow_traffic" {
  default = "ALL"
}

# name of aws_key_pair ssh key to attach to VM's
variable "ssh_key_name" {}

variable "csoc_account_id" {
  default = "433568766270"
}

variable "peering_cidr" {
  default = "10.128.0.0/20"
}

variable "peering_vpc_id" {
  default = "vpc-e2b51d99"
}

variable "csoc_managed" {
  default = true
}

variable "organization_name" {
  description = "for tagging purposes"
  default     = "Basic Service"
}

variable "availability_zones" {
  description = "AZ to be used by EKS nodes"
  default     = ["us-east-1a", "us-east-1c", "us-east-1d"]
}

variable "squid_image_search_criteria" {
  description = "Search criteria for squid AMI look up"
  default     = "ubuntu/images/hvm-ssd/ubuntu-bionic-18.04-amd64-server-*"
}

variable "squid_instance_drive_size" {
  description = "Volume size for the squid instance"
  default     = 8
}

variable "squid_instance_type" {
  description = "Instance type for HA squid instances"
  default     = "t3.medium"
}

variable "squid_bootstrap_script" {
  description = "Script to run on deployment for the HA squid instances"
  default     = "squid_running_on_docker.sh"
}

variable  "deploy_single_proxy" {
  description = "Single instance plus HA"
  default     = false
}

variable "squid_extra_vars" {
  description = "additional variables to pass along with the bootstrapscript"
}

variable "automation_repo" {
  description = "repo holding the squid startup scripts"
  default     = "https://github.com/uc-cdis/cloud-automation.git"
}

variable "branch" {
  description = "For testing purposes, when something else than the master"
  default     = "master"
}


variable "squid_ssh_keys_repo" {
  description = "Optional repo containing squid authorized key files"
  default     = ""
}

variable "squid_ssh_admin_keys_file" {
  description = "Repo-relative path to admin authorized_keys file"
  default     = ""
}

variable "squid_ssh_user_keys_file" {
  description = "Repo-relative path to sftp user authorized_keys file"
  default     = ""
}

variable "squid_whitelist_repo" {
  description = "Optional repo containing squid whitelist files"
  default     = ""
}

variable "squid_ftp_whitelist_file" {
  description = "Repo-relative path to ftp whitelist file"
  default     = ""
}

variable "squid_web_whitelist_file" {
  description = "Repo-relative path to web whitelist file"
  default     = ""
}

variable "squid_web_wildcard_whitelist_file" {
  description = "Repo-relative path to web wildcard whitelist file"
  default     = ""
}

variable "squid_script_repo" {
  description = "Optional repo containing squid helper scripts"
  default     = ""
}

variable "squid_updatewhitelist_script_file" {
  description = "Repo-relative path to updatewhitelist script"
  default     = ""
}

variable "squid_healthcheck_script_file" {
  description = "Repo-relative path to healthcheck script"
  default     = ""
}

variable "fence-bot_bucket_access_arns" {
  description = "When fence bot has to access another bucket that wasn't created by the VPC module"
}

variable "deploy_ha_squid" {
  description = "should you want to deploy HA-squid"
  default     = false
}

variable "squid_cluster_desired_capasity" {
  description = "If ha squid is enabled and you want to set your own capasity"
  default     = 2
}

variable "squid_cluster_min_size" {
  description = "If ha squid is enabled and you want to set your own min size"
  default     = 1
}

variable "squid_cluster_max_size" {
  description = "If ha squid is enabled and you want to set your own max size"
  default     = 3
}

variable "single_squid_instance_type" {
  description = "Single squid instance type"
}

variable "network_expansion" {
  description = "Let k8s wokers use /22 subnets per AZ"
  default     = false
}

variable "activation_id" {
  default = ""
}

variable "customer_id" {
  default = ""
}

variable "slack_webhook" {
  default = ""
}

variable "fips" {
  default = false
}

variable "deploy_cloud_trail" {
  default = true
}

variable "send_logs_to_csoc" {
  default = true
}

variable "commons_log_retention" {
  description = "value in days for the cloudwatch log retention period"
  default = "3650"
}

variable "squid_image_ssm_parameter_name" {
  description = "If provided, use this SSM parameter to get the AMI ID at launch time instead of squid_image_search_criteria"
}
  
variable "force_delete_bucket" {
  description = "Force delete the data bucket"
  default     = false
}

variable "ha_squid_single_instance" {
  description = "If true, deploy a single instance of squid in an autoscaling group"
  default     = false
}

variable "sqs_encryption_enabled" {
  description = "Enable server-side encryption for the SQS queue"
  type        = bool
  default     = true
}

variable "sqs_kms_key_id" {
  description = "KMS Key ID to use for server-side encryption. If not provided, the default AWS managed key will be used."
  type        = string
  default     = ""
}

variable "enable_key_rotation" {
  description = "Enable automatic rotation of the KMS key created for the data bucket SNS/SQS encryption. Ignored when sqs_kms_key_id is provided."
  type        = bool
  default     = true
}

variable "role_arn" {
  description = "The ARN of the role to use for ES"
  default     = ""
}

variable "squid_refresh_enabled" {
  description = "Rotate squid nodes weekly onto the latest golden AMI via a scheduled ASG instance refresh"
  default     = true
}

variable "squid_refresh_schedule" {
  description = "EventBridge Scheduler expression (America/Chicago) for the squid instance refresh"
  default     = "cron(0 6 ? * SUN *)"
}
