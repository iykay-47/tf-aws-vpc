variable "region" {
  type        = string
  default     = "us-east-2"
  description = "Network region"
}

variable "input_az" {
  type    = bool
  default = false
}

variable "az" {
  type    = list(string)
  default = ["us-east-2a"]
}

variable "http_port" {
  type    = number
  default = 80
}

variable "https_port" {
  type    = number
  default = 443
}

variable "ssh_port" {
  type    = number
  default = 22
}

variable "my_ip" {
  type    = string
  default = ""
}

variable "db_port" {
  type    = number
  default = 3306
}

variable "project_name" {
  type    = string
  default = "emage-tech-vpc"
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}