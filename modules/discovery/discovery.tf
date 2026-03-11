data "aws_vpn_connections" "all" {}

data "aws_nat_gateways" "all" {
  filter {
    name   = "state"
    values = ["available"]
  }
}

locals {
  vpn_map = {
    for v in data.aws_vpn_connections.all.vpn_connections :
    v.id => try(v.tags["Domain"], "")
  }

  natgw_map = {
    for n in data.aws_nat_gateways.all.nat_gateways :
    n.id => try(n.tags["Domain"], "")
  }

  st_vpn_ids   = [for id, domain in local.vpn_map : id if lower(domain) == "st"]
  ot_vpn_ids   = [for id, domain in local.vpn_map : id if lower(domain) == "ot"]
  st_natgw_ids = [for id, domain in local.natgw_map : id if lower(domain) == "st"]
  ot_natgw_ids = [for id, domain in local.natgw_map : id if lower(domain) == "ot"]
}

output "st_vpn_ids"   { value = local.st_vpn_ids }
output "ot_vpn_ids"   { value = local.ot_vpn_ids }
output "st_natgw_ids" { value = local.st_natgw_ids }
output "ot_natgw_ids" { value = local.ot_natgw_ids }
