# =============================================================================
# output.tf — GÖREV 3: apply bitince terminalde gösterilecek değerler
# Sonradan görmek için:  terraform output web_public_ip
# Script'te kullanmak için (tırnaksız): terraform output -raw web_public_ip
# =============================================================================

# EC2'nin public IP adresi → tarayıcıda http://<IP>/durum.txt
output "web_public_ip" {
  value       = aws_instance.web.public_ip
  description = "EC2 Public Adresses"
}
