# =============================================================================
# subnet.tf — VPC'yi 3 küçük ağa (subnet) bölüyoruz
# Her subnet /24 → 256 IP (AWS bunların 5'ini kendine ayırır).
# Farklı Availability Zone'lara (ayrı veri merkezleri) yaydık ki biri çökse
# diğerleri çalışmaya devam edebilsin.
# "Public" olmalarının sebebi: route.tf'de hepsi IGW'ye giden tabloya bağlanıyor.
# =============================================================================

# Subnet-1: EC2 instance bu subnet'te çalışacak (bkz. ec2.tf)
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id # Hangi VPC'nin içinde? → referans (vpc.tf)
  cidr_block              = "10.0.0.0/24"   # 10.0.0.0 – 10.0.0.255
  availability_zone       = "eu-central-1a" # AZ, provider'daki region ile uyumlu olmalı
  map_public_ip_on_launch = true            # Buraya açılan EC2'ye otomatik public IP verir

  tags = {
    Name = "public-subnet-1"
  }
}

# Subnet-2
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24" # 10.0.1.0 – 10.0.1.255
  availability_zone       = "eu-central-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-2"
  }
}

# Subnet-3
resource "aws_subnet" "public_3" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24" # 10.0.2.0 – 10.0.2.255
  availability_zone       = "eu-central-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-3"
  }
}
