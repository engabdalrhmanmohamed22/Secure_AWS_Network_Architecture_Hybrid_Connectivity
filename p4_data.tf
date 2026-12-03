# Person 4 - lookups and locals (يستخدموا موارد Person 1 مباشرة)
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  p4_vpc_id                  = aws_vpc.main.id
  p4_private_subnet_ids      = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  p4_private_route_table_ids = [aws_route_table.private.id]
}
