# =============================================================================
# vpc.tf — Ağın kendisi (VPC) ve internete açılan kapısı (Internet Gateway)
# =============================================================================

# VPC (Virtual Private Cloud): AWS içinde sana ait, izole özel ağ.
# 10.0.0.0/16 → 10.0.0.0 – 10.0.255.255 arası ~65.000 IP adresi.
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "odev-vpc" # AWS Console'da görünen isim
  }
}

# Internet Gateway (IGW): VPC'nin internete açılan kapısı.
# Tek başına yetmez; route table'da "0.0.0.0/0 → IGW" yönlendirmesi de gerekir (route.tf).
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id # Bu kapı hangi VPC'ye takılacak? → yukarıdaki VPC

  tags = {
    Name = "odev-igw"
  }
}
