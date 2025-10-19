variable "name" {
  type = string
}

variable "runtime" {
  type    = string
  default = "python3.12"
}

variable "handler" {
  type    = string
  default = "handler.lambda_handler"
}

variable "zip_path" {
  type = string
}

variable "memory_mb" {
  type    = number
  default = 256
}

variable "timeout_s" {
  type    = number
  default = 10
}

variable "env" {
  type    = map(string)
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "pc_amount" {
  type    = number
  default = 0
}

variable "log_retention_days" {
  type    = number
  default = 30
}