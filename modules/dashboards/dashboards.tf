variable "region" { type = string }
variable "st_vpc_id" { type = string }
variable "ot_vpc_id" { type = string }
variable "st_tgw_id" { type = string }
variable "ot_tgw_id" { type = string }
variable "st_firewall_name" { type = string }
variable "ot_firewall_name" { type = string }
variable "st_flow_log_group_name" { type = string }
variable "ot_flow_log_group_name" { type = string }
variable "st_vpns" { type = list(string) }
variable "ot_vpns" { type = list(string) }
variable "st_natgws" { type = list(string) }
variable "ot_natgws" { type = list(string) }
variable "zscaler_st_instances" { type = list(string) }
variable "zscaler_ot_instances" { type = list(string) }

locals {
  st_vpn_metrics = flatten([
    for vpn in var.st_vpns : [
      ["AWS/VPN","TunnelState","VpnId",vpn],
      [".","TunnelDataIn",".","."],
      [".","TunnelDataOut",".","."],
      [".","TunnelPacketLoss",".","."],
      [".","TunnelLatency",".","."]
    ]
  ])

  ot_vpn_metrics = flatten([
    for vpn in var.ot_vpns : [
      ["AWS/VPN","TunnelState","VpnId",vpn],
      [".","TunnelDataIn",".","."],
      [".","TunnelDataOut",".","."],
      [".","TunnelPacketLoss",".","."],
      [".","TunnelLatency",".","."]
    ]
  ])

  st_natgw_metrics = flatten([
    for nat in var.st_natgws : [
      ["AWS/NATGateway","BytesInFromDestination","NatGatewayId",nat],
      [".","BytesOutToDestination",".","."],
      [".","ActiveConnectionCount",".","."],
      [".","ConnectionAttemptCount",".","."],
      [".","ErrorPortAllocation",".","."]
    ]
  ])

  ot_natgw_metrics = flatten([
    for nat in var.ot_natgws : [
      ["AWS/NATGateway","BytesInFromDestination","NatGatewayId",nat],
      [".","BytesOutToDestination",".","."],
      [".","ActiveConnectionCount",".","."],
      [".","ConnectionAttemptCount",".","."],
      [".","ErrorPortAllocation",".","."]
    ]
  ])

  st_zscaler_metrics = flatten([
    for id in var.zscaler_st_instances : [
      ["AWS/EC2","CPUUtilization","InstanceId",id],
      [".","NetworkIn",".","."],
      [".","NetworkOut",".","."],
      [".","StatusCheckFailed",".","."]
    ]
  ])

  ot_zscaler_metrics = flatten([
    for id in var.zscaler_ot_instances : [
      ["AWS/EC2","CPUUtilization","InstanceId",id],
      [".","NetworkIn",".","."],
      [".","NetworkOut",".","."],
      [".","StatusCheckFailed",".","."]
    ]
  ])
}

resource "aws_cloudwatch_dashboard" "st_dashboard" {
  dashboard_name = "st-network-observability"
  dashboard_body = jsonencode({
    widgets = [
      {
        type="metric", x=0, y=0, width=12, height=6,
        properties={ metrics=local.st_vpn_metrics, region=var.region, stat="Average", period=60, title="ST VPN Health, Latency and Packet Loss" }
      },
      {
        type="metric", x=12, y=0, width=12, height=6,
        properties={ metrics=[["AWS/TransitGateway","BytesIn","TransitGateway",var.st_tgw_id],[".","BytesOut",".","."],[".","PacketDropCount",".","."]], region=var.region, stat="Sum", period=300, title="ST TGW Traffic and Drops" }
      },
      {
        type="metric", x=0, y=6, width=12, height=6,
        properties={ metrics=local.st_natgw_metrics, region=var.region, stat="Sum", period=300, title="ST NAT Gateway Traffic and Connections" }
      },
      {
        type="metric", x=12, y=6, width=12, height=6,
        properties={ metrics=[["AWS/NetworkFirewall","DroppedPackets","FirewallName",var.st_firewall_name],[".","PassedPackets",".","."],[".","BytesProcessed",".","."],[".","PacketsProcessed",".","."]], region=var.region, stat="Sum", period=300, title="ST Network Firewall Deep Metrics" }
      },
      {
        type="log", x=0, y=12, width=12, height=6,
        properties={ query="SOURCE '${var.st_flow_log_group_name}' | fields @timestamp, srcAddr, dstAddr, action, bytes | stats sum(bytes) as totalBytes by srcAddr, dstAddr, action | sort totalBytes desc | limit 20", region=var.region, title="ST Flow Log Analytics" }
      },
      {
        type="metric", x=12, y=12, width=12, height=6,
        properties={ metrics=local.st_zscaler_metrics, region=var.region, stat="Average", period=300, title="ST Zscaler Appliance" }
      }
    ]
  })
}

resource "aws_cloudwatch_dashboard" "ot_dashboard" {
  dashboard_name = "ot-network-observability"
  dashboard_body = jsonencode({
    widgets = [
      {
        type="metric", x=0, y=0, width=12, height=6,
        properties={ metrics=local.ot_vpn_metrics, region=var.region, stat="Average", period=60, title="OT VPN Health, Latency and Packet Loss" }
      },
      {
        type="metric", x=12, y=0, width=12, height=6,
        properties={ metrics=[["AWS/TransitGateway","BytesIn","TransitGateway",var.ot_tgw_id],[".","BytesOut",".","."],[".","PacketDropCount",".","."]], region=var.region, stat="Sum", period=300, title="OT TGW Traffic and Drops" }
      },
      {
        type="metric", x=0, y=6, width=12, height=6,
        properties={ metrics=local.ot_natgw_metrics, region=var.region, stat="Sum", period=300, title="OT NAT Gateway Traffic and Connections" }
      },
      {
        type="metric", x=12, y=6, width=12, height=6,
        properties={ metrics=[["AWS/NetworkFirewall","DroppedPackets","FirewallName",var.ot_firewall_name],[".","PassedPackets",".","."],[".","BytesProcessed",".","."],[".","PacketsProcessed",".","."]], region=var.region, stat="Sum", period=300, title="OT Network Firewall Deep Metrics" }
      },
      {
        type="log", x=0, y=12, width=12, height=6,
        properties={ query="SOURCE '${var.st_flow_log_group_name}' | fields @timestamp, srcAddr, dstAddr, action, bytes | stats sum(bytes) as totalBytes by srcAddr, dstAddr, action | sort totalBytes desc | limit 20", region=var.region, title="OT Flow Log Analytics" }
      },
      {
        type="metric", x=12, y=12, width=12, height=6,
        properties={ metrics=local.ot_zscaler_metrics, region=var.region, stat="Average", period=300, title="OT Zscaler Appliance" }
      }
    ]
  })
}

resource "aws_cloudwatch_dashboard" "noc_dashboard" {
  dashboard_name = "network-noc-heatmap"
  dashboard_body = jsonencode({
    widgets = [
      {
        type="alarm", x=0, y=0, width=24, height=6,
        properties={ title="Alarm Status Overview", alarms=[] }
      },
      {
        type="metric", x=0, y=6, width=12, height=6,
        properties={ metrics=[["AWS/TransitGateway","PacketDropCount","TransitGateway",var.st_tgw_id],["AWS/TransitGateway","PacketDropCount","TransitGateway",var.ot_tgw_id]], region=var.region, stat="Sum", period=300, title="ST vs OT TGW Drops" }
      },
      {
        type="metric", x=12, y=6, width=12, height=6,
        properties={ metrics=[["AWS/NetworkFirewall","DroppedPackets","FirewallName",var.st_firewall_name],["AWS/NetworkFirewall","DroppedPackets","FirewallName",var.ot_firewall_name]], region=var.region, stat="Sum", period=300, title="ST vs OT Firewall Drops" }
      }
    ]
  })
}
