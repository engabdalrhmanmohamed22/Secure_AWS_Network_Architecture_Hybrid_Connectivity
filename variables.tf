variable "db_password" {
  description = "RDS database password"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8 && length(var.db_password) <= 41 && !can(regex("[/@\"\\s]", var.db_password))
    error_message = "db_password must be 8–41 characters and must not contain '/', '@', '\"', or spaces."
  }
}
