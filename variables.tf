variable "region" {
  type    = string
  default = "us-east-1"
}

variable "azs" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}

variable "office_public_ip" {
  description = "Public address of the office router. The default is a documentation-only address."
  type        = string
  default     = "203.0.113.2"
}

variable "office_network" {
  description = "Office network to announce to AWS over BGP. It must exist in the router's routing table."
  type        = string
  default     = "10.10.0.0/16"
}

variable "office_wan_interface" {
  type    = string
  default = "GigabitEthernet0/0/0"
}

variable "office_asn" {
  type    = number
  default = 65010

  validation {
    condition     = var.office_asn >= 64512 && var.office_asn <= 65534 && var.office_asn != 64512
    error_message = "Use a private AS number from 64513 to 65534. AWS uses 64512 here."
  }
}
