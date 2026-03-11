# AWS ST / OT Network Observability v2

This Terraform repo creates a production-oriented CloudWatch monitoring stack for **ST** and **OT** environments.

## Included

- ST dashboard
- OT dashboard
- NOC heatmap dashboard
- Flow log analytics widgets
- ST TGW and OT TGW monitoring
- TGW attachment monitoring widgets
- VPN latency and packet loss widgets
- NAT gateway connection metrics
- AWS Network Firewall deep and rule-level metrics widgets
- Zscaler appliance EC2 monitoring
- Auto-discovery of ST/OT VPNs and NAT gateways
- SNS email notifications
- 60+ CloudWatch alarms generated dynamically

## Dashboards

- `st-network-observability`
- `ot-network-observability`
- `network-noc-heatmap`

## SNS notifications

Terraform creates:
- an SNS topic: `st-ot-network-observability-alerts`
- an email subscription to `alarm_email`

After `terraform apply`, confirm the SNS subscription email. Alarm emails will start only after confirmation.

## Auto-discovery tags

Resources are filtered by:
- `Domain=st`
- `Domain=ot`

Update the discovery filters if your tag key/value is different.

## Deploy

```bash
terraform init
terraform plan
terraform apply
```
