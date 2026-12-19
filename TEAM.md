# Team

This project was built by a four-person team on the DEPI cloud security track.
The work was split by area, and each person's Terraform files are prefixed with
their number (`p1_`, `p2_`, `p3_`, `p4_`) so the merged root module stays
readable and every change is attributable.

| Member | Area | Files |
|---|---|---|
| Person 1 — Mostafa | Core network: VPC, subnets, route tables, internet and NAT gateways, Transit Gateway hub, ALB | `vpc.tf`, `subnets.tf`, `route_tables.tf`, `internet_gateway.tf`, `nat_gateway.tf`, `p1_tgw_minimal.tf`, `alb.tf` |
| Person 2 — Abdalrahman Aldessouki | Security: security groups, NACLs, SSM access, WAF | `p2_security_groups.tf`, `p2_nacls_ssm.tf`, `p2_client_vpn_sg.tf`, `p2_waf.tf`, `p2_outputs.tf` |
| Person 3 — Mohamed | Hybrid connectivity and forensics: site-to-site IPsec VPN, Client VPN with mutual TLS, simulated on-premises VPC, IR evidence bucket and snapshots | `p3_variables.tf`, `p3_site_to_site_vpn.tf`, `p3_client_vpn.tf`, `p3_ir_forensics.tf`, `p3_outputs.tf` |
| Person 4 — Arwa | Edge and operations: CloudFront, VPC endpoints, monitoring and alarms, IR runbook | `p4_cloudfront.tf`, `p4_endpoints.tf`, `p4_monitoring.tf`, `p4_data.tf`, `p4_variables.tf`, `p4_outputs.tf`, `docs/p4/IR_RUNBOOK.md` |

## How we worked

- One shared root module, one state, one `Project = "depi-team-1"` tag across
  every resource, so the merged configuration plans as a single stack.
- Each member owned their own files and variables, prefixed to avoid collisions,
  and merged into the root rather than working in separate branches of a fork.
- The network design, the CIDR plan and the resource addresses were agreed
  before anyone wrote Terraform, which is why the per-person files reference
  each other's resources without conflicts.

## Reference implementation

A solo reference build of the same network, written before the team project
started, is kept separately: it was used to validate the design and as a working
example for the team to read from. It is not part of this repository.

https://github.com/engabdalrhmanmohamed22/aws-hybrid-network-terraform
