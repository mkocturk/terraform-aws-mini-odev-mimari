# =============================================================================
# route.tf — Trafiğin nereye gideceğini belirleyen "yol tabelası"
# 1 Route Table + 1 Route (0.0.0.0/0 → IGW) + 3 Association
# =============================================================================

# Route Table: yönlendirme kurallarını tutan tablo (tabelanın kendisi).
# VPC içi trafik (10.0.0.0/16 → local) kuralını AWS otomatik ekler.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "odev-public-rt"
  }
}

# Route: tabeladaki yazı → "VPC dışına giden her şey IGW'den çıksın".
# 0.0.0.0/0 = "her yer" (eşleşen daha özel bir kural yoksa bunu kullan).
resource "aws_route" "internet" {
  route_table_id         = aws_route_table.public.id    # Hangi tabloya yazılacak?
  destination_cidr_block = "0.0.0.0/0"                  # Hedef: tüm internet
  gateway_id             = aws_internet_gateway.main.id # Nereden çıkacak? → IGW (vpc.tf)
}

# Association: tabelayı binalara asmak.
# Bir subnet'i route table'a bağlamazsan VPC'nin "main" tablosunu kullanır;
# o tabloda IGW kuralı olmadığı için subnet internete çıkamaz.

# Subnet-1 → public route table
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

# Subnet-2 → public route table
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# Subnet-3 → public route table
resource "aws_route_table_association" "public_3" {
  subnet_id      = aws_subnet.public_3.id
  route_table_id = aws_route_table.public.id
}
