# Secure AWS Network Architecture & Hybrid Connectivity

## Full Documentation & Test / Verification Guide

Hybrid Connectivity & Private Access

**Repository:** `Secure_AWS_Network_Architecture_Hybrid_Connectivity`

**AWS Region:** `us-east-1` | **Project Tag:** `depi-team-1` | **CLI Profile:** `depi-team-1` | **Terraform:** `>= 1.10` (`hashicorp/aws ~> 6.0`, `hashicorp/tls`)

## 1. Architecture & Terraform Design Overview

### 1.1 Person 3 Terraform File Inventory

All files merged into the repository root alongside Person 1 and Person 4. Every variable and output is prefixed with `p3_` to guarantee zero naming collisions, and resource tags inherit `Project = "depi-team-1"` and `ManagedBy = "terraform"` from `backend.tf`.

| File | Purpose | Key Shared Addresses Referenced | 
| ----- | ----- | ----- | 
| `p3_variables.tf` | Input variables, CIDRs, ASN, and cost/IR toggles (`p3_enable_client_vpn`, `p3_enable_simulated_onprem`, `p3_enable_ir_snapshot`) | None | 
| `p3_site_to_site_vpn.tf` | Customer Gateway, TGW-attached Site-to-Site IPsec VPN, CloudWatch VPN tunnel logs, TGW route association/static route, and optional simulated on-prem Libreswan VPC/EC2 | `aws_vpc.main`, `aws_ec2_transit_gateway.main`, `aws_ec2_transit_gateway_route_table.main` | 
| `p3_client_vpn.tf` | Auto-generated mutual TLS PKI (CA, server, client certs imported to ACM), Client VPN Endpoint (split-tunnel, UDP 443), private subnet associations, authorization rules, and on-prem routes | `aws_vpc.main`, `aws_subnet.private_1`, `aws_subnet.private_2`, `aws_security_group.client_vpn` | 
| `p3_ir_forensics.tf` | Encrypted, versioned, public-blocked S3 IR Evidence bucket and on-demand forensic EBS snapshot resource | `data.aws_caller_identity.p3_current` | 
| `p3_outputs.tf` | Tunnel IPs, sensitive pre-shared keys, Client VPN Endpoint ID/DNS, sensitive client cert/key PEMs, IR bucket name, and snapshot ID | All `p3_*` resources | 

### 1.2 Network Addressing & CIDR Plan

| Network / Component | CIDR / Value | Terraform Address | Owner | 
| ----- | ----- | ----- | ----- | 
| Main VPC | `10.0.0.0/16` | `aws_vpc.main` | Person 1 | 
| Public Subnets (AZ1 / AZ2) | `10.0.1.0/24`, `10.0.2.0/24` | `aws_subnet.public_1`, `aws_subnet.public_2` | Person 1 | 
| Private Subnets (AZ1 / AZ2) | `10.0.11.0/24`, `10.0.12.0/24` | `aws_subnet.private_1`, `aws_subnet.private_2` | Person 1 | 
| Transit Gateway (Hub) | Amazon ASN `64512` | `aws_ec2_transit_gateway.main` | Person 1 | 
| Simulated On-Premises VPC | `192.168.0.0/16` (Public `192.168.1.0/24`) | `aws_vpc.p3_onprem[0]` | Person 3 | 
| Customer Gateway (On-Prem) | BGP ASN `65000`, static IPsec | `aws_customer_gateway.p3_onprem` | Person 3 | 
| AWS Client VPN Pool | `10.100.0.0/22` (VPC DNS `10.0.0.2`) | `aws_ec2_client_vpn_endpoint.p3_main[0]` | Person 3 | 
| IR Forensic Evidence Bucket | `depi-team-1-ir-evidence-<account-id>` | `aws_s3_bucket.p3_ir_evidence` | Person 3 | 

### 1.3 Core Architecture Diagram Checklist (Week 1 Deliverable)

Build the diagram in **draw.io (diagrams.net)** using official AWS architecture icons and export both `.drawio` and `.png`:

* **Main VPC (`10.0.0.0/16`) across `us-east-1a` and `us-east-1b`:** Public Subnets (`10.0.1.0/24`, `10.0.2.0/24`) hosting ALB and NAT Gateway; Private Subnets (`10.0.11.0/24`, `10.0.12.0/24`) hosting EC2 App tier and RDS MySQL.

* **Security Boundaries:** Internet Gateway, Route Tables (Public vs. Private), Security Group chaining (`ALB SG -> EC2 SG -> RDS SG`), Public/Private NACLs, and SSM Session Manager access path.

* **Hybrid Connectivity Layer:** Transit Gateway (`ASN 64512`) connecting Main VPC to Site-to-Site IPsec VPN (`Tunnel 1` & `Tunnel 2`) and Simulated On-Premises VPC (`192.168.0.0/16`), plus AWS Client VPN (`10.100.0.0/22`) terminating on `private_1` and `private_2` with `aws_security_group.client_vpn`.

## 2. Direct Connect (DX) Concepts & Hybrid Connectivity Comparison

AWS Direct Connect establishes a dedicated physical fiber connection between an on-premises data center or colocation facility and an AWS Direct Connect Location, bypassing the public internet for predictable latency and high throughput.

* **Connection Types:** Dedicated Connections (`1 Gbps`, `10 Gbps`, `100 Gbps`, `400 Gbps` physical ports) or Hosted Connections (`50 Mbps` to `25 Gbps` provisioned via an AWS Direct Connect Partner).

* **Virtual Interfaces (VIFs):**

  * **Private VIF:** Connects directly to a single VPC via a Virtual Private Gateway (VGW).

  * **Public VIF:** Accesses public AWS endpoints (S3, DynamoDB, CloudFront) over the private fiber link.

  * **Transit VIF:** Connects to a **Direct Connect Gateway** attached to up to 6 **Transit Gateways** across regions—the recommended pattern for our hub-and-spoke TGW architecture.

* **Routing & Encryption:** Uses **eBGP** for dynamic route exchange. Direct Connect is private Layer 2/3 fiber but is not encrypted by default; production designs enable **MACsec** (Layer 2 encryption on 10G/100G dedicated ports) or run an **IPsec Site-to-Site VPN over a Public/Transit VIF** for end-to-end encryption.

* **High Availability:** Pair dual Direct Connect links across two separate DX Locations, or configure **AWS Site-to-Site VPN as an automated BGP failover backup** over the internet.

| Feature | AWS Site-to-Site VPN | AWS Client VPN | AWS Direct Connect | 
| ----- | ----- | ----- | ----- | 
| **Use Case** | Site/branch network to AWS VPC/TGW | Remote engineers accessing private VPC resources | High-bandwidth, low-latency enterprise DC to AWS | 
| **Transport** | Public Internet (IPsec ESP / UDP 4500) | Public Internet (OpenVPN over TLS / UDP 443) | Dedicated physical fiber cross-connect | 
| **Built-in Encryption** | Yes (IPsec AES-256) | Yes (TLS 1.2/1.3 + mutual certs) | Optional (MACsec or IPsec VPN over DX) | 
| **Throughput** | Up to 1.25 Gbps per tunnel (scales via TGW ECMP) | Scales per concurrent client session | 1 Gbps to 100+ Gbps (up to 400 Gbps with LAG) | 
| **Provisioning Time** | Minutes via Terraform | Minutes via Terraform | Weeks (physical fiber & LOA-CFA) | 

## 3. AWS Global Accelerator vs. CloudFront vs. Route 53 (Week 3 Deliverable)

| Dimension | AWS Global Accelerator | Amazon CloudFront | Amazon Route 53 | 
| ----- | ----- | ----- | ----- | 
| **OSI Layer** | Layer 4 (TCP / UDP) | Layer 7 (HTTP / HTTPS) | Layer 7 DNS (UDP/TCP 53) | 
| **Entry Point** | 2 static Anycast IPv4 addresses routed over AWS global backbone | Global Edge Locations with TLS termination & WAF | Authoritative DNS nameservers | 
| **Caching** | None (proxies every packet directly to regional endpoints) | Full edge caching for static & dynamic HTTP content | None (client/resolver DNS TTL caching only) | 
| **Failover Speed** | Instant (seconds — static Anycast IPs never change, zero DNS TTL lag) | Fast (Origin Failover Groups on HTTP 4xx/5xx) | Governed by DNS TTL (typically 30–60s+) | 
| **Ideal Workloads** | Non-HTTP protocols (IoT, VoIP, MQTT, gaming), firewall IP allowlisting, instant multi-region active-active failover | Web apps, APIs, S3 static sites, media delivery, AWS WAF & Shield edge defense | Domain hosting, Private Hosted Zones, latency/geo/weighted health-checked DNS | 

4. ## Step-by-Step Test & Verification Procedures

### Phase 1: Terraform Pre-Flight Validation

Run these checks from the repository root before applying or opening a Pull Request:

```
# 1. Confirm formatting and HCL syntax
terraform fmt -check -recursive
terraform validate

# 2. Verify plan creates all resources with depi-team-1 tags and zero errors
terraform plan -no-color | tee plan_output.txt


```

**Pass criteria:**

* `terraform validate` returns `Success! The configuration is valid.`

* Every `p3_*` resource shows `"Project" = "depi-team-1"`, `"ManagedBy" = "terraform"`, `"Owner" = "Person3"`, and `"Track" = "Hybrid-Connectivity"`.

* CIDRs have zero overlap: `10.0.0.0/16` (Main VPC), `10.100.0.0/22` (Client VPN), `192.168.0.0/16` (On-Prem).

### Phase 2: Baseline VPC Connectivity Tests

Execute after Person 1's VPC/EC2/ALB/RDS and Person 2's Security Groups/NACLs are deployed:

| Test ID | Source | Destination | Verification Command | Expected Result |  | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| **V1-01** | Public Internet | ALB (`http://<alb_dns_name>`) | `curl -i http://<alb_dns_name>` | `HTTP/1.1 200 OK` returning `Project 2 - Application Server` |  | 
| **V1-02** | Public Internet | Private EC2 (`<ec2_private_ip>`) | `nc -zv -w 3 <ec2_private_ip> 80` | Timeout / unreachable (private subnet, no public IP) |  | 
| **V1-03** | Public Internet | RDS (`<rds_endpoint>:3306`) | `nc -zv -w 3 <rds_endpoint> 3306` | Timeout / unreachable (`publicly_accessible = false`) |  | 
| **V1-04** | Local Terminal | Private EC2 via SSM | `aws ssm start-session --target <instance_id> --profile depi-team-1` | Shell opens over SSM without SSH keys or public IP |  | 
| **V1-05** | Private EC2 | RDS (`<rds_endpoint>:3306`) | `nc -zv <rds_endpoint> 3306` | `Connected to <rds_endpoint> 3306` |  | 
| **V1-06** | Private EC2 | Outbound Internet (NAT GW) | `curl -I https://aws.amazon.com` | `HTTP/2 200` (NAT egress works; inbound remains blocked) |  | 

### Phase 3: Site-to-Site VPN & Transit Gateway Verification

#### Step 3.1 — Retrieve Terraform Outputs

```
export ONPREM_IP=$(terraform output -raw p3_sim_onprem_router_public_ip)
export VPN_ID=$(terraform output -raw p3_s2s_vpn_connection_id)
export TGW_ATTACH_ID=$(terraform output -raw p3_s2s_vpn_tgw_attachment_id)
export TUNNEL1_IP=$(terraform output -raw p3_s2s_vpn_tunnel1_address)
export TUNNEL1_PSK=$(terraform output -raw p3_s2s_vpn_tunnel1_preshared_key)
export TUNNEL2_IP=$(terraform output -raw p3_s2s_vpn_tunnel2_address)
export TUNNEL2_PSK=$(terraform output -raw p3_s2s_vpn_tunnel2_preshared_key)


```

#### Step 3.2 — Configure Libreswan on the Simulated On-Premises EC2

Create `/etc/ipsec.d/aws-tgw.conf` (configure both tunnels for redundancy):

```
conn aws-tunnel1
    authby=secret
    auto=start
    left=%defaultroute
    leftid=<ONPREM_IP>
    leftsubnet=192.168.0.0/16
    right=<TUNNEL1_IP>
    rightsubnet=10.0.0.0/16
    ike=aes256-sha2_256;modp2048
    phase2alg=aes256-sha2_256;modp2048
    ikelifetime=28800s
    salifetime=3600s
    dpddelay=10
    dpdtimeout=30
    dpdaction=restart_by_peer

conn aws-tunnel2
    authby=secret
    auto=start
    left=%defaultroute
    leftid=<ONPREM_IP>
    leftsubnet=192.168.0.0/16
    right=<TUNNEL2_IP>
    rightsubnet=10.0.0.0/16
    ike=aes256-sha2_256;modp2048
    phase2alg=aes256-sha2_256;modp2048
    ikelifetime=28800s
    salifetime=3600s
    dpddelay=10
    dpdtimeout=30
    dpdaction=restart_by_peer


```

Create `/etc/ipsec.d/aws-tgw.secrets`:

```
<ONPREM_IP> <TUNNEL1_IP> : PSK "<TUNNEL1_PSK>"
<ONPREM_IP> <TUNNEL2_IP> : PSK "<TUNNEL2_PSK>"


```

Restart IPsec and verify active Security Associations:

```
sudo chmod 600 /etc/ipsec.d/aws-tgw.secrets
sudo systemctl restart ipsec
sudo ipsec status | grep -E "aws-tunnel|ESTABLISHED"
sudo ipsec whack --trafficstatus


```

#### Step 3.3 — Verify AWS Tunnel Telemetry, TGW Routes & End-to-End Traffic

```
# 1. Confirm AWS sees Tunnel 1 / Tunnel 2 status = UP
aws ec2 describe-vpn-connections \
  --vpn-connection-ids "$VPN_ID" \
  --query "VpnConnections[0].VgwTelemetry[*].{OutsideIP:OutsideIpAddress,Status:Status,LastChange:LastStatusChange,Message:StatusMessage}" \
  --output table --profile depi-team-1

# 2. Confirm TGW Route Table has active route for 192.168.0.0/16 -> VPN Attachment
TGW_RT_ID=$(aws ec2 describe-transit-gateway-route-tables \
  --filters "Name=tag:Name,Values=depi-team-1-tgw-main-rt" \
  --query "TransitGatewayRouteTables[0].TransitGatewayRouteTableId" \
  --output text --profile depi-team-1)

aws ec2 search-transit-gateway-routes \
  --transit-gateway-route-table-id "$TGW_RT_ID" \
  --filters "Name=state,Values=active" \
  --query "Routes[*].{CIDR:DestinationCidrBlock,Type:Type,State:State,Attachment:TransitGatewayAttachments[0].TransitGatewayAttachmentId}" \
  --output table --profile depi-team-1

# 3. Confirm VPN tunnel logs are arriving in CloudWatch
aws logs describe-log-streams \
  --log-group-name "/aws/vpn/depi-team-1-site-to-site" \
  --order-by LastEventTime --descending --limit 5 \
  --output table --profile depi-team-1


```

#### Step 3.4 — Bidirectional Private Connectivity Test

From the simulated on-prem EC2 (`192.168.1.x`), ping and test HTTP to the Main VPC private EC2 (`10.0.11.x`):

```
ping -c 4 <ec2_private_ip>
nc -zv <ec2_private_ip> 80


```

| Test ID | Check | Pass Criteria |  | 
| ----- | ----- | ----- | ----- | 
| **V2-01** | Libreswan `ipsec status` | `IPsec SA established` for `aws-tunnel1` (and `aws-tunnel2`) |  | 
| **V2-02** | AWS `VgwTelemetry` | At least one tunnel (ideally both) reports `Status: UP` |  | 
| **V2-03** | TGW Route Table | `192.168.0.0/16` active pointing to VPN attachment; `10.0.0.0/16` active pointing to Main VPC attachment |  | 
| **V2-04** | Private-to-Private Ping | `0% packet loss` from `192.168.1.x` to `<ec2_private_ip>` |  | 
| **V2-05** | CloudWatch VPN Logs | JSON IKE/IPsec negotiation events visible in `/aws/vpn/depi-team-1-site-to-site` |  | 

### Phase 4: AWS Client VPN Verification

#### Step 4.1 — Verify Endpoint, Associations & Authorization Rules in AWS

```
export CVPN_ID=$(terraform output -raw p3_client_vpn_endpoint_id)

aws ec2 describe-client-vpn-endpoints \
  --client-vpn-endpoint-ids "$CVPN_ID" \
  --query "ClientVpnEndpoints[0].{ID:ClientVpnEndpointId,Status:Status.Code,CIDR:ClientCidrBlock,SplitTunnel:SplitTunnel,DNS:DnsName}" \
  --output table --profile depi-team-1

aws ec2 describe-client-vpn-target-networks \
  --client-vpn-endpoint-id "$CVPN_ID" \
  --query "ClientVpnTargetNetworks[*].{Subnet:TargetNetworkId,Status:Status.Code}" \
  --output table --profile depi-team-1

aws ec2 describe-client-vpn-authorization-rules \
  --client-vpn-endpoint-id "$CVPN_ID" \
  --query "AuthorizationRules[*].{CIDR:DestinationCidr,AllGroups:AccessAll,Status:Status.Code}" \
  --output table --profile depi-team-1


```

#### Step 4.2 — Export `.ovpn` Profile & Embed Mutual TLS Cert/Key

```
aws ec2 export-client-vpn-client-configuration \
  --client-vpn-endpoint-id "$CVPN_ID" \
  --output text --profile depi-team-1 > depi-team-1-client.ovpn

{
  echo "<cert>"
  terraform output -raw p3_client_vpn_client_cert_pem
  echo "</cert>"
  echo "<key>"
  terraform output -raw p3_client_vpn_client_key_pem
  echo "</key>"
} >> depi-team-1-client.ovpn


```

#### Step 4.3 — Connect & Verify Private Access + Split-Tunneling

1. Import `depi-team-1-client.ovpn` into **AWS VPN Client** (or OpenVPN) and click **Connect**.

2. Run verification commands from your local machine:

   ```
   # Confirm assigned IP is inside 10.100.0.0/22
   ip addr show tun0 || ipconfig
   
   # Confirm direct private reachability to Main VPC EC2
   ping -c 4 <ec2_private_ip>
   curl -s http://<ec2_private_ip>
   
   # Confirm CloudWatch connection log recorded your session
   aws logs get-log-events \
     --log-group-name "/aws/client-vpn/depi-team-1" \
     --log-stream-name "connections" \
     --limit 10 --profile depi-team-1
   
   
   ```

| Test ID | Check | Pass Criteria |  | 
| ----- | ----- | ----- | ----- | 
| **V3-01** | Endpoint & Subnets | Endpoint `available`; both `private_1` and `private_2` `associated` |  | 
| **V3-02** | Mutual TLS Connect | Client connects cleanly using `.ovpn` and receives `10.100.x.x` IP |  | 
| **V3-03** | Private EC2 Access | `ping` and `curl http://<ec2_private_ip>` succeed directly from laptop |  | 
| **V3-04** | Split-Tunneling | Normal internet traffic still exits local ISP while `10.0.0.0/16` routes over tunnel |  | 
| **V3-05** | Connection Logs | Session connect/disconnect events logged in `/aws/client-vpn/depi-team-1` |  | 

## 5. Final Handoff Checklist for Person 1 (Final Secure Network Report)

* `[ ]` **Terraform Code:** `p3_variables.tf`, `p3_site_to_site_vpn.tf`, `p3_client_vpn.tf`, `p3_ir_forensics.tf`, `p3_outputs.tf`, and `.terraform.lock.hcl` merged via PR.

* `[ ]` **Week 1 Deliverables:** Core Architecture Diagram (`.drawio` + `.png`) and completed Baseline VPC Connectivity Test Matrix (`V1-01` through `V1-06`).

* `[ ]` **Week 2 Deliverables:** Site-to-Site VPN & Client VPN verification logs (`V2-01`–`V2-05`, `V3-01`–`V3-05`), Direct Connect concepts write-up, and Hybrid Connectivity Test Report.

* `[ ]` **Week 3 Deliverable:** Global Accelerator vs. CloudFront vs. Route 53 comparison table and architecture recommendation.

* `[ ]` **Week 4 Deliverables:** Completed IR Chain-of-Custody Log, Forensic Snapshot ID, and S3 Evidence Bucket verification screenshots.
