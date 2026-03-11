variable "st_vpc_id" { type = string }
variable "ot_vpc_id" { type = string }
variable "st_flow_log_group_name" { type = string }
variable "ot_flow_log_group_name" { type = string }

resource "aws_cloudwatch_log_group" "st_flowlogs" {
  name              = var.st_flow_log_group_name
  retention_in_days = 30
}

resource "aws_cloudwatch_log_group" "ot_flowlogs" {
  name              = var.ot_flow_log_group_name
  retention_in_days = 30
}
