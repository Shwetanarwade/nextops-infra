variable "name" {
  description = "Prefix for the repository names"
  type        = string
}

variable "repositories" {
  type = list(string)
}

variable "images_to_keep" {
  type    = number
  default = 3
}
