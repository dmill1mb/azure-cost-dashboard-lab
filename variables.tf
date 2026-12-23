variable "yourname" {
  description = "Your name, lowercase, no spaces. Makes resource names unique."
  type        = string
}

variable "location" {
  description = "Azure region for the resources."
  type        = string
  default     = "centralus"
}

variable "alert_email" {
  description = "Email that receives cost alerts. Set with $env:TF_VAR_alert_email, never in a file."
  type        = string
  sensitive   = true
}

variable "budget_amount" {
  description = "Monthly budget in US dollars. Alerts fire at 25%, 50% and 100% of this."
  type        = number
  default     = 200
}

variable "budget_start_date" {
  description = "First day of the current month or a later one, RFC3339 format. Example: 2026-12-01T00:00:00Z"
  type        = string
  default     = "2026-12-01T00:00:00Z"

  validation {
    condition     = can(regex("^\\d{4}-\\d{2}-01T00:00:00Z$", var.budget_start_date))
    error_message = "Use the first day of a month, like 2026-12-01T00:00:00Z."
  }
}

variable "tags" {
  type = map(string)
  default = {
    project     = "cost-dashboard"
    environment = "dev"
    managed_by  = "terraform"
  }
}

variable "logic_app_callback_url" {
  description = "Logic App trigger URL from the designer. Contains a signature. Set with $env:TF_VAR_logic_app_callback_url, never in a file."
  type        = string
  sensitive   = true
}

