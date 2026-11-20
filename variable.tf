# GÖREV 1: SSH'a izin verilecek tek IP adresi.
# /32 = yalnızca bu tek IP. Kendi IP'ni öğrenmek için:
#   curl -s https://checkip.amazonaws.com
# Ev internetinde IP zamanla değişebilir; SSH timeout verirse güncelle.
# Değer kodda DEĞİL, git'e girmeyen terraform.tfvars dosyasında tutulur
# (örnek için: terraform.tfvars.example). Böylece kişisel IP repoda görünmez.
variable "admin_cidr" {
  description = "SSH (22) erisimine izin verilen admin IP adresi (CIDR, ornek: 1.2.3.4/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && endswith(var.admin_cidr, "/32")
    error_message = "admin_cidr tek bir IP olmali ve /32 ile bitmeli (ornek: 1.2.3.4/32)."
  }
}

# EC2'ye yüklenecek SSH public key dosyasının yolu (ec2.tf → aws_key_pair).
# Sadece .pub (açık) anahtar okunur; gizli anahtar asla Terraform'a girmez.
variable "ssh_public_key_path" {
  description = "EC2 SSH erisimi icin kullanilacak public key dosyasinin yolu"
  type        = string
  default     = "~/.ssh/odev_key.pub"
}
