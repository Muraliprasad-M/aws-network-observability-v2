resource "aws_sns_topic" "network_alerts" {
  name = "st-ot-network-observability-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.network_alerts.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

module "discovery" {
  source = "./modules/discovery"
}

module "flowlogs" {
  source = "./modules/flowlogs"

  st_vpc_id              = var.st_vpc_id
  ot_vpc_id              = var.ot_vpc_id
  st_flow_log_group_name = var.st_flow_log_group_name
  ot_flow_log_group_name = var.ot_flow_log_group_name
}

module "dashboards" {
  source = "./modules/dashboards"

  region = var.region

  st_vpc_id = var.st_vpc_id
  ot_vpc_id = var.ot_vpc_id

  st_tgw_id = var.st_tgw_id
  ot_tgw_id = var.ot_tgw_id

  st_firewall_name = var.st_firewall_name
  ot_firewall_name = var.ot_firewall_name

  st_flow_log_group_name = var.st_flow_log_group_name
  ot_flow_log_group_name = var.ot_flow_log_group_name

  st_vpns   = module.discovery.st_vpn_ids
  ot_vpns   = module.discovery.ot_vpn_ids
  st_natgws = module.discovery.st_natgw_ids
  ot_natgws = module.discovery.ot_natgw_ids

  zscaler_st_instances = var.zscaler_st_instances
  zscaler_ot_instances = var.zscaler_ot_instances
}

module "alarms" {
  source = "./modules/alarms"

  region = var.region

  st_tgw_id = var.st_tgw_id
  ot_tgw_id = var.ot_tgw_id

  st_vpn_ids   = module.discovery.st_vpn_ids
  ot_vpn_ids   = module.discovery.ot_vpn_ids
  st_natgw_ids = module.discovery.st_natgw_ids
  ot_natgw_ids = module.discovery.ot_natgw_ids

  st_firewall_name = var.st_firewall_name
  ot_firewall_name = var.ot_firewall_name

  zscaler_st_instances = var.zscaler_st_instances
  zscaler_ot_instances = var.zscaler_ot_instances

  sns_topic_arn = aws_sns_topic.network_alerts.arn
}
