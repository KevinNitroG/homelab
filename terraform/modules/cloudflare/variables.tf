variable "account_id" {
  type = string
}

variable "zone_id" {
  type = string
}

variable "dns_records" {
  type = map(object({
    id      = string
    type    = string
    content = string
    ttl     = optional(number, 1)
    comment = optional(string)
  }))
}
