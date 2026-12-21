# Office to AWS VPN with automatic failover

Connects an office to AWS over two encrypted tunnels with BGP, and writes the matching Cisco router config for you.

```mermaid
graph LR
  O[Office 10.10.0.0/16] --> R[Cisco router]
  R -->|tunnel 1| V[AWS VPN gateway]
  R -->|tunnel 2| V
  V --> C[VPC 10.40.0.0/16]
```

## Test it

```powershell
terraform init
```
```powershell
terraform test
```

## Building it for real

The tests need no AWS account and cost nothing. `terraform apply` creates real resources and **costs about $1.20 a day**, plus traffic (approximate US prices, December 2026, so check AWS pricing first). Set a billing alert, and run `terraform destroy` the same day.

**Not done yet:** this has only been tested against simulated AWS, never deployed to a real account.

Set `office_public_ip` first, then show the router config with `terraform output -raw router_config`. **It contains the VPN keys, and so does the Terraform state file.** Keep both out of Git. The router config has not been tried on a real router either.

## Learn it

[LESSON.md](LESSON.md) explains how it works, with exercises and interview questions.

## Credits

[terraform-aws-vpc](https://github.com/terraform-aws-modules/terraform-aws-vpc) and [terraform-aws-vpn-gateway](https://github.com/terraform-aws-modules/terraform-aws-vpn-gateway) (both Apache-2.0) build the AWS side. The router template and tests are this project's own.

Built with AI assistance.
