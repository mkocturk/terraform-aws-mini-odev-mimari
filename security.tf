# =============================================================================
# security.tf — EC2'nin güvenlik duvarı (Security Group)
# Varsayılan kural: açıkça izin verilmeyen her GELEN bağlantı reddedilir.
# Stateful çalışır: izin verilen bir isteğin cevabı otomatik geri döner.
# =============================================================================

resource "aws_security_group" "web" {
  name   = "odev-web-sg"
  vpc_id = aws_vpc.main.id # SG, EC2 ile aynı VPC'de olmak zorunda

  # GELEN: HTTP (80) — web sitesine herkes erişebilsin
  ingress {
    from_port   = 80 # Port aralığının başı
    to_port     = 80 # Port aralığının sonu (tek port → ikisi aynı)
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Kaynak: tüm internet
    description = "HTTP"
  }

  # GELEN: SSH (22) — GÖREV 1: sadece kendi IP adresimiz bağlanabilsin
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr] # Kaynak: variable.tf'deki IP (/32 = tek IP)
    description = "SSH - Admin"
  }

  # GİDEN: her şeye izin ver.
  # Terraform SG oluştururken AWS'nin varsayılan giden kuralını siler; bu blok
  # olmazsa EC2 "dnf install httpd" ile paket indiremez, user_data başarısız olur.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # -1 = tüm protokoller (tcp, udp, icmp...)
    cidr_blocks = ["0.0.0.0/0"]
  }
}
