variable "region" { type = string }
variable "st_tgw_id" { type = string }
variable "ot_tgw_id" { type = string }
variable "st_vpn_ids" { type = list(string) }
variable "ot_vpn_ids" { type = list(string) }
variable "st_natgw_ids" { type = list(string) }
variable "ot_natgw_ids" { type = list(string) }
variable "st_firewall_name" { type = string }
variable "ot_firewall_name" { type = string }
variable "zscaler_st_instances" { type = list(string) }
variable "zscaler_ot_instances" { type = list(string) }
variable "sns_topic_arn" { type = string }

locals {
  vpn_ids = concat(var.st_vpn_ids, var.ot_vpn_ids)
  natgw_ids = concat(var.st_natgw_ids, var.ot_natgw_ids)

  vpn_alarm_defs = {
    tunnel_down  = { metric_name = "TunnelState",      comparison_operator = "LessThanThreshold",    threshold = 1,   statistic = "Minimum", period = 60 }
    packet_loss  = { metric_name = "TunnelPacketLoss", comparison_operator = "GreaterThanThreshold", threshold = 5,   statistic = "Average", period = 60 }
    high_latency = { metric_name = "TunnelLatency",    comparison_operator = "GreaterThanThreshold", threshold = 100, statistic = "Average", period = 60 }
    data_in_low  = { metric_name = "TunnelDataIn",     comparison_operator = "LessThanThreshold",    threshold = 1,   statistic = "Average", period = 300 }
  }

  nat_alarm_defs = {
    port_alloc_errors  = { metric_name = "ErrorPortAllocation", comparison_operator = "GreaterThanThreshold", threshold = 0,  statistic = "Sum", period = 60 }
    active_conn_high   = { metric_name = "ActiveConnectionCount", comparison_operator = "GreaterThanThreshold", threshold = 100000, statistic = "Average", period = 300 }
    conn_attempt_high  = { metric_name = "ConnectionAttemptCount", comparison_operator = "GreaterThanThreshold", threshold = 100000, statistic = "Sum", period = 300 }
    bytes_out_high     = { metric_name = "BytesOutToDestination", comparison_operator = "GreaterThanThreshold", threshold = 1000000000, statistic = "Sum", period = 300 }
  }

  tgw_alarm_defs = {
    st_packet_drop = { tgw = var.st_tgw_id, metric_name = "PacketDropCount", comparison_operator = "GreaterThanThreshold", threshold = 10, statistic = "Sum", period = 300 }
    st_bytes_in    = { tgw = var.st_tgw_id, metric_name = "BytesIn",          comparison_operator = "GreaterThanThreshold", threshold = 5000000000, statistic = "Sum", period = 300 }
    st_bytes_out   = { tgw = var.st_tgw_id, metric_name = "BytesOut",         comparison_operator = "GreaterThanThreshold", threshold = 5000000000, statistic = "Sum", period = 300 }
    ot_packet_drop = { tgw = var.ot_tgw_id, metric_name = "PacketDropCount", comparison_operator = "GreaterThanThreshold", threshold = 10, statistic = "Sum", period = 300 }
    ot_bytes_in    = { tgw = var.ot_tgw_id, metric_name = "BytesIn",          comparison_operator = "GreaterThanThreshold", threshold = 5000000000, statistic = "Sum", period = 300 }
    ot_bytes_out   = { tgw = var.ot_tgw_id, metric_name = "BytesOut",         comparison_operator = "GreaterThanThreshold", threshold = 5000000000, statistic = "Sum", period = 300 }
  }

  firewall_alarm_defs = {
    st_dropped_packets = { firewall = var.st_firewall_name, metric_name = "DroppedPackets", comparison_operator = "GreaterThanThreshold", threshold = 100, statistic = "Sum", period = 300 }
    st_bytes_processed = { firewall = var.st_firewall_name, metric_name = "BytesProcessed", comparison_operator = "GreaterThanThreshold", threshold = 1000000000, statistic = "Sum", period = 300 }
    st_packets_processed = { firewall = var.st_firewall_name, metric_name = "PacketsProcessed", comparison_operator = "GreaterThanThreshold", threshold = 1000000, statistic = "Sum", period = 300 }
    st_passed_packets = { firewall = var.st_firewall_name, metric_name = "PassedPackets", comparison_operator = "GreaterThanThreshold", threshold = 1000000, statistic = "Sum", period = 300 }
    ot_dropped_packets = { firewall = var.ot_firewall_name, metric_name = "DroppedPackets", comparison_operator = "GreaterThanThreshold", threshold = 100, statistic = "Sum", period = 300 }
    ot_bytes_processed = { firewall = var.ot_firewall_name, metric_name = "BytesProcessed", comparison_operator = "GreaterThanThreshold", threshold = 1000000000, statistic = "Sum", period = 300 }
    ot_packets_processed = { firewall = var.ot_firewall_name, metric_name = "PacketsProcessed", comparison_operator = "GreaterThanThreshold", threshold = 1000000, statistic = "Sum", period = 300 }
    ot_passed_packets = { firewall = var.ot_firewall_name, metric_name = "PassedPackets", comparison_operator = "GreaterThanThreshold", threshold = 1000000, statistic = "Sum", period = 300 }
  }

  zscaler_alarm_defs = {
    cpu_high         = { metric_name = "CPUUtilization",   comparison_operator = "GreaterThanThreshold", threshold = 80, statistic = "Average", period = 300 }
    status_failed    = { metric_name = "StatusCheckFailed",comparison_operator = "GreaterThanThreshold", threshold = 0,  statistic = "Maximum", period = 60 }
    network_in_high  = { metric_name = "NetworkIn",        comparison_operator = "GreaterThanThreshold", threshold = 1000000000, statistic = "Sum", period = 300 }
    network_out_high = { metric_name = "NetworkOut",       comparison_operator = "GreaterThanThreshold", threshold = 1000000000, statistic = "Sum", period = 300 }
  }
}

resource "aws_cloudwatch_metric_alarm" "vpn_alarms" {
  for_each = {
    for pair in flatten([
      for vpn in local.vpn_ids : [
        for name, cfg in local.vpn_alarm_defs : {
          key = "${vpn}-${name}"
          vpn = vpn
          name = name
          cfg = cfg
        }
      ]
    ]) : pair.key => pair
  }

  alarm_name          = "vpn-${each.value.name}-${each.value.vpn}"
  comparison_operator = each.value.cfg.comparison_operator
  evaluation_periods  = 1
  metric_name         = each.value.cfg.metric_name
  namespace           = "AWS/VPN"
  period              = each.value.cfg.period
  statistic           = each.value.cfg.statistic
  threshold           = each.value.cfg.threshold
  alarm_actions       = [var.sns_topic_arn]
  dimensions = { VpnId = each.value.vpn }
}

resource "aws_cloudwatch_metric_alarm" "natgw_alarms" {
  for_each = {
    for pair in flatten([
      for nat in local.natgw_ids : [
        for name, cfg in local.nat_alarm_defs : {
          key = "${nat}-${name}"
          nat = nat
          name = name
          cfg = cfg
        }
      ]
    ]) : pair.key => pair
  }

  alarm_name          = "natgw-${each.value.name}-${each.value.nat}"
  comparison_operator = each.value.cfg.comparison_operator
  evaluation_periods  = 1
  metric_name         = each.value.cfg.metric_name
  namespace           = "AWS/NATGateway"
  period              = each.value.cfg.period
  statistic           = each.value.cfg.statistic
  threshold           = each.value.cfg.threshold
  alarm_actions       = [var.sns_topic_arn]
  dimensions = { NatGatewayId = each.value.nat }
}

resource "aws_cloudwatch_metric_alarm" "tgw_alarms" {
  for_each = local.tgw_alarm_defs

  alarm_name          = "tgw-${each.key}"
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = 1
  metric_name         = each.value.metric_name
  namespace           = "AWS/TransitGateway"
  period              = each.value.period
  statistic           = each.value.statistic
  threshold           = each.value.threshold
  alarm_actions       = [var.sns_topic_arn]
  dimensions = { TransitGateway = each.value.tgw }
}

resource "aws_cloudwatch_metric_alarm" "firewall_alarms" {
  for_each = local.firewall_alarm_defs

  alarm_name          = "nfw-${each.key}"
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = 1
  metric_name         = each.value.metric_name
  namespace           = "AWS/NetworkFirewall"
  period              = each.value.period
  statistic           = each.value.statistic
  threshold           = each.value.threshold
  alarm_actions       = [var.sns_topic_arn]
  dimensions = { FirewallName = each.value.firewall }
}

resource "aws_cloudwatch_metric_alarm" "zscaler_st_alarms" {
  for_each = {
    for pair in flatten([
      for id in var.zscaler_st_instances : [
        for name, cfg in local.zscaler_alarm_defs : {
          key = "st-${id}-${name}"
          id = id
          name = name
          cfg = cfg
        }
      ]
    ]) : pair.key => pair
  }

  alarm_name          = "zscaler-${each.value.name}-${each.value.id}"
  comparison_operator = each.value.cfg.comparison_operator
  evaluation_periods  = 1
  metric_name         = each.value.cfg.metric_name
  namespace           = "AWS/EC2"
  period              = each.value.cfg.period
  statistic           = each.value.cfg.statistic
  threshold           = each.value.cfg.threshold
  alarm_actions       = [var.sns_topic_arn]
  dimensions = { InstanceId = each.value.id }
}

resource "aws_cloudwatch_metric_alarm" "zscaler_ot_alarms" {
  for_each = {
    for pair in flatten([
      for id in var.zscaler_ot_instances : [
        for name, cfg in local.zscaler_alarm_defs : {
          key = "ot-${id}-${name}"
          id = id
          name = name
          cfg = cfg
        }
      ]
    ]) : pair.key => pair
  }

  alarm_name          = "zscaler-${each.value.name}-${each.value.id}"
  comparison_operator = each.value.cfg.comparison_operator
  evaluation_periods  = 1
  metric_name         = each.value.cfg.metric_name
  namespace           = "AWS/EC2"
  period              = each.value.cfg.period
  statistic           = each.value.cfg.statistic
  threshold           = each.value.cfg.threshold
  alarm_actions       = [var.sns_topic_arn]
  dimensions = { InstanceId = each.value.id }
}
