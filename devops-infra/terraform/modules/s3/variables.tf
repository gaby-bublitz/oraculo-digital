variable "bucket_name" {
  description = "Nome globalmente único do bucket"
  type        = string
}

variable "versioning_enabled" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
