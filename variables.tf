variable "yc_zone" {
  description = "Yandex Cloud zone"
  type        = string
  default     = "ru-central1-b"
}

variable "yc_token" {
  description = "Yandex Cloud OAuth token"
  type        = string
  default     = "y0__xDDlKsQGMHdEyCZjKiFFFOKFkciGP6iuExxh5v8sTR4wuHU"
}

variable "yc_cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
  default     = ""
}

variable "yc_folder_id" {
  description = "Yandex Cloud folder ID"
  type        = string
  default     = "b1g8r60asks5id3tnddr"
}

variable "image_id" {
  description = "ID of the image to use for the boot disk"
  type        = string
  default     = "fd85bll745cg76f707mq"
}

variable "ssh_public_key" {
  description = "SSH public key"
  type        = string
  default     = ""
}
