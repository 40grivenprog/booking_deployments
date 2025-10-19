variable "name_prefix" {
  description = "Prefix for secret names (e.g., 'dev/booking-api')"
  type        = string
}

variable "secrets" {
  description = "Map of secrets to create"
  type = map(object({
    value       = string
    description = string
  }))
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

