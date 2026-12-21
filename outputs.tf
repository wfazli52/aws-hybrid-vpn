output "router_config" {
  description = "Paste into the office router. Show it with: terraform output -raw router_config"
  value       = local.router_config
  sensitive   = true
}

output "vpn_connection_id" {
  value = module.vpn.vpn_connection_id
}
