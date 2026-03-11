variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "st_vpc_id" { type = string }
variable "ot_vpc_id" { type = string }

variable "st_tgw_id" { type = string }
variable "ot_tgw_id" { type = string }

variable "st_firewall_name" { type = string }
variable "ot_firewall_name" { type = string }

variable "st_flow_log_group_name" {
  type    = string
  default = "/aws/vpc/st/flowlogs"
}

variable "ot_flow_log_group_name" {
  type    = string
  default = "/aws/vpc/ot/flowlogs"
}

variable "zscaler_st_instances" {
  type    = list(string)
  default = []
}

variable "zscaler_ot_instances" {
  type    = list(string)
  default = []
}

variable "alarm_email" {
  type = string
}
