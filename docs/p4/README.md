# Person 4 - Edge, Private Endpoints & Monitoring

الملفات `p4_*.tf` في جذر الريبو (نفس الـ root module بتاع الفريق)، وبتستخدم:
`aws_vpc.main`, `aws_subnet.private_1/2`, `aws_route_table.private`, `aws_instance.app`, `var.ec2_security_group_id`.

| Week | المطلوب | الملفات |
|---|---|---|
| 1 | توثيق SG/NACL والـ deployment | `docs/p4/document_rules.sh` |
| 2 | VPC Endpoints + PrivateLink | `p4_endpoints.tf` |
| 3 | CloudFront + S3 lab / edge architecture | `p4_cloudfront.tf` |
| 4 | Flow Logs, CloudWatch, Athena, Traffic Mirroring, IR | `p4_monitoring.tf`, `docs/p4/IR_RUNBOOK.md` |

Variables كلها ليها defaults. المفعّل افتراضياً: endpoints, CloudFront, flow logs, alarms, Athena.
مقفول افتراضياً: `p4_enable_privatelink_demo`, `p4_enable_traffic_mirroring`.

## Tests
- `aws s3 ls` من EC2 خاص عبر SSM (S3 gateway endpoint)، و`nslookup ssm.us-east-1.amazonaws.com` يرجّع IP خاص.
- `curl -I https://<p4_cloudfront_domain>` => 200 + HSTS؛ `http://` => 301؛ `https://<bucket>.s3.amazonaws.com/index.html` => 403.
- ولّدي REJECTs (nc -zv <ip> 22 من instance تاني) وبعد ~5 دقايق شوفي alarm وAthena queries (00 ثم 01-06).

## ملاحظات
- Traffic Mirroring بيشتغل على Nitro فقط.
- Interface endpoints والـ NLB بيتحاسبوا بالساعة => `terraform destroy` بعد التسليم.
- Private DNS للـ endpoints محتاج `enable_dns_support` و`enable_dns_hostnames` على الـ VPC.
