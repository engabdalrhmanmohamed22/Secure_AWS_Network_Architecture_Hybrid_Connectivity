# Person 4 variables (كلها ليها defaults، مفيش حاجة لازم تتحط في tfvars)
variable "p4_enable_privatelink_demo" {
  description = "PrivateLink demo (NLB + Endpoint Service + consumer endpoint) على aws_instance.app"
  type        = bool
  default     = false
}

variable "p4_enable_traffic_mirroring" {
  type    = bool
  default = false
}

variable "p4_mirror_source_eni_id" {
  description = "ENI للـ instance المراقَب (لازم Nitro)"
  type        = string
  default     = ""
}

variable "p4_mirror_target_eni_id" {
  description = "ENI للـ collector instance"
  type        = string
  default     = ""
}

variable "p4_alarm_email" {
  type    = string
  default = ""
}
