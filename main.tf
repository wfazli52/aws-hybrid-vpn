# Joins an office to AWS with two encrypted tunnels. BGP moves traffic to the
# second tunnel by itself when the first one fails.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name            = "hybrid"
  cidr            = var.vpc_cidr
  azs             = var.azs
  private_subnets = [for i, _ in var.azs : cidrsubnet(var.vpc_cidr, 8, i)]

  enable_vpn_gateway                 = true
  amazon_side_asn                    = 64512
  propagate_private_route_tables_vgw = true
  customer_gateways                  = { office = { bgp_asn = var.office_asn, ip_address = var.office_public_ip } }
}

module "vpn" {
  source  = "terraform-aws-modules/vpn-gateway/aws"
  version = "4.0.1"

  vpc_id                        = module.vpc.vpc_id
  vpn_gateway_id                = module.vpc.vgw_id
  customer_gateway_id           = module.vpc.cgw_ids[0]
  create_vpn_gateway_attachment = false # the VPC module already attached it

  # Allow only strong settings. AWS also accepts older, weaker ones by default.
  tunnel1_ike_versions                 = ["ikev2"]
  tunnel2_ike_versions                 = ["ikev2"]
  tunnel1_phase1_encryption_algorithms = ["AES256"]
  tunnel2_phase1_encryption_algorithms = ["AES256"]
  tunnel1_phase2_encryption_algorithms = ["AES256"]
  tunnel2_phase2_encryption_algorithms = ["AES256"]
  tunnel1_phase1_integrity_algorithms  = ["SHA2-256"]
  tunnel2_phase1_integrity_algorithms  = ["SHA2-256"]
  tunnel1_phase2_integrity_algorithms  = ["SHA2-256"]
  tunnel2_phase2_integrity_algorithms  = ["SHA2-256"]
  tunnel1_phase1_dh_group_numbers      = [14]
  tunnel2_phase1_dh_group_numbers      = [14]
  tunnel1_phase2_dh_group_numbers      = [14]
  tunnel2_phase2_dh_group_numbers      = [14]
}

locals {
  router_config = templatefile("${path.module}/office-router.tftpl", {
    office_asn = var.office_asn
    office_net = cidrhost(var.office_network, 0)
    office_msk = cidrnetmask(var.office_network)
    wan        = var.office_wan_interface
    tunnels = [
      { n = 1, peer = module.vpn.vpn_connection_tunnel1_address, key = module.vpn.tunnel1_preshared_key,
      us = module.vpn.vpn_connection_tunnel1_cgw_inside_address, them = module.vpn.vpn_connection_tunnel1_vgw_inside_address },
      { n = 2, peer = module.vpn.vpn_connection_tunnel2_address, key = module.vpn.tunnel2_preshared_key,
      us = module.vpn.vpn_connection_tunnel2_cgw_inside_address, them = module.vpn.vpn_connection_tunnel2_vgw_inside_address },
    ]
  })
}
