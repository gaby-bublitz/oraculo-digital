variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "oraculo-digital"
}

variable "vpc_id" {
  type = string
}

variable "subnet_cidr" {
  type    = string
  default = "10.17.0.0/24"
}

variable "availability_zone" {
  type    = string
  default = "us-east-1a"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "instance_profile" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "volume_size" {
  type    = number
  default = 50
}
