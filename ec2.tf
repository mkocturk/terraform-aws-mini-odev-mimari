# =============================================================================
# ec2.tf — Sunucu (EC2 instance) ve SSH anahtarı
# =============================================================================

# "data" bloğu bir şey OLUŞTURMAZ, AWS'den bilgi OKUR.
# Burada region'daki en güncel Amazon Linux 2023 imajının (AMI) ID'sini buluyoruz;
# AMI ID'leri region'a göre değiştiği için elle yazmak yerine aratıyoruz.
data "aws_ami" "amazon_linux" {
  most_recent = true       # Birden fazla eşleşme varsa en yenisini al
  owners      = ["amazon"] # Sadece Amazon'un resmî imajları (güvenlik için)

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"] # AL2023, 64-bit Intel/AMD (t3 ailesine uygun)
  }
}

# SSH için public key'i AWS'ye yükler (private key bilgisayarından hiç çıkmaz).
# Anahtar çifti ~/.ssh/odev_key (gizli) ve ~/.ssh/odev_key.pub (açık) olarak üretildi.
# Bağlanmak için: ssh -i ~/.ssh/odev_key ec2-user@<web_public_ip>
resource "aws_key_pair" "odev" {
  key_name   = "terraform-odev-key"                      # AWS'de görünecek isim
  public_key = file(pathexpand(var.ssh_public_key_path)) # pathexpand: "~" işaretini ev dizinine çevirir
}

# EC2 instance: Apache'nin çalışacağı sanal sunucu
resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id # İşletim sistemi (yukarıdaki data bloğu)
  instance_type          = "t3.micro"                   # 2 vCPU, 1 GB RAM
  key_name               = aws_key_pair.odev.key_name   # SSH anahtarı
  vpc_security_group_ids = [aws_security_group.web.id]  # Liste (_ids): birden fazla SG takılabilir
  subnet_id              = aws_subnet.public_1.id       # Tek değer (_id): Subnet-1'de çalışır

  # İlk açılışta root olarak BİR KEZ çalışan kurulum script'i (Apache, Git, durum.txt).
  # file() dosyayı okuyup içeriğini EC2'ye verir.
  user_data = file("user_data.sh")

  # GÖREV 2: tag'ler
  tags = {
    Name        = "terraform-odev-instance" # Console'daki "Name" sütununda görünür
    Environment = "training"                # Hangi ortamda kullanıldığı
  }
}
