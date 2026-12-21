# Runs without an AWS account: every AWS answer is simulated.
mock_provider "aws" {
  mock_resource "aws_vpn_connection" {
    defaults = {
      tunnel1_address            = "198.51.100.1"
      tunnel1_cgw_inside_address = "169.254.10.2"
      tunnel1_vgw_inside_address = "169.254.10.1"
      tunnel1_preshared_key      = "testkeyone"
      tunnel2_address            = "198.51.100.2"
      tunnel2_cgw_inside_address = "169.254.20.2"
      tunnel2_vgw_inside_address = "169.254.20.1"
      tunnel2_preshared_key      = "testkeytwo"
    }
  }
}

run "router_gets_two_tunnels" {
  assert {
    condition = alltrue([for want in [
      "interface Tunnel1", "interface Tunnel2",
      "tunnel destination 198.51.100.1", "tunnel destination 198.51.100.2",
      "ip address 169.254.10.2 255.255.255.252", "pre-shared-key testkeytwo",
    ] : strcontains(output.router_config, want)])
    error_message = "The router config is missing part of a tunnel."
  }
}

run "bgp_uses_both_tunnels" {
  assert {
    condition = alltrue([for want in [
      "router bgp 65010", "neighbor 169.254.10.1 remote-as 64512", "neighbor 169.254.20.1 remote-as 64512",
      "network 10.10.0.0 mask 255.255.0.0", "neighbor 169.254.20.1 activate",
    ] : strcontains(output.router_config, want)])
    error_message = "BGP would not fail over."
  }
}

run "reserved_as_number_is_rejected" {
  command = plan
  variables {
    office_asn = 64512
  }
  expect_failures = [var.office_asn]
}
