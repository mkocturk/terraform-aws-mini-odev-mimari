# Terraform AWS – VPC + EC2 Web Server

![Terraform](https://img.shields.io/badge/Terraform-1.x-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-eu--central--1-FF9900?logo=amazonwebservices&logoColor=white)
![Apache](https://img.shields.io/badge/Apache-httpd-D22128?logo=apache&logoColor=white)
![Amazon Linux](https://img.shields.io/badge/Amazon%20Linux-2023-232F3E?logo=linux&logoColor=white)

**[English](#-english) · [Türkçe](#-türkçe)**

A production-style AWS network built with **Terraform**: a custom VPC with three public subnets across availability zones, an Internet Gateway, routing, a locked-down Security Group, and an EC2 instance that **bootstraps itself** into an Apache web server via `user_data`, pulling its site content from a separate Git repository.

---

## 🏗 Architecture

```mermaid
flowchart TB
    user(["👤 User / Browser"])
    admin(["🔐 Admin<br/>(admin_cidr /32)"])
    gh[("GitHub<br/>site repo")]

    subgraph aws["AWS · eu-central-1"]
        igw["Internet Gateway"]
        subgraph vpc["VPC · 10.0.0.0/16"]
            rt["Public Route Table<br/>0.0.0.0/0 → IGW"]
            subgraph s1["Public Subnet 1 · 10.0.0.0/24 · AZ a"]
                ec2["EC2 t3.micro<br/>Amazon Linux 2023<br/>Apache + Git"]
            end
            s2["Public Subnet 2<br/>10.0.1.0/24 · AZ b"]
            s3["Public Subnet 3<br/>10.0.2.0/24 · AZ c"]
            sg{{"Security Group<br/>80 ← 0.0.0.0/0<br/>22 ← admin_cidr"}}
        end
    end

    user -- "HTTP :80" --> igw
    admin -- "SSH :22" --> igw
    igw --> rt
    rt -.-> s1 & s2 & s3
    sg --- ec2
    ec2 -- "git clone (user_data)" --> gh
```

---

## 🇬🇧 English

### What this project does

| # | Feature | Implementation |
|---|---------|----------------|
| 1 | **SSH restricted to a single IP** | Security Group port 22 only allows `var.admin_cidr` (validated to be a `/32`); port 80 is open to the world |
| 2 | **Resource tagging** | EC2 tagged `Name = terraform-odev-instance`, `Environment = training` |
| 3 | **Terraform output** | `web_public_ip` prints the server's public IP after `apply`, so the console is never needed |
| 4 | **Automated bootstrap** | `user_data.sh` installs Apache + Git, deploys the site from GitHub, writes `/var/www/html/durum.txt` |

### Resources created (13)

| Resource | Count | Details |
|----------|:-----:|---------|
| `aws_vpc` | 1 | `10.0.0.0/16` |
| `aws_subnet` | 3 | `10.0.0.0/24`, `10.0.1.0/24`, `10.0.2.0/24` in AZs a/b/c, auto-assign public IP |
| `aws_internet_gateway` | 1 | Attached to the VPC |
| `aws_route_table` | 1 | Shared public route table |
| `aws_route` | 1 | `0.0.0.0/0 → IGW` |
| `aws_route_table_association` | 3 | One per subnet |
| `aws_security_group` | 1 | HTTP open, SSH admin-only, all egress |
| `aws_key_pair` | 1 | Uploads a local **public** key only |
| `aws_instance` | 1 | `t3.micro`, latest Amazon Linux 2023 AMI (looked up via `data "aws_ami"`) |

### Project structure

```
.
├── main.tf                    # Terraform + AWS provider configuration
├── vpc.tf                     # VPC and Internet Gateway
├── subnet.tf                  # 3 public subnets across AZs
├── route.tf                   # Route table, internet route, associations
├── security.tf                # Security Group (HTTP / SSH)
├── ec2.tf                     # AMI lookup, key pair, EC2 instance
├── variable.tf                # Input variables (with validation)
├── output.tf                  # web_public_ip output
├── user_data.sh               # EC2 bootstrap script
└── terraform.tfvars.example   # Template for your personal values
```

### Usage

**Prerequisites:** Terraform ≥ 1.x, AWS CLI configured (`aws configure`), an SSH key pair.

```bash
# 1. Create an SSH key (private key never leaves your machine)
ssh-keygen -t ed25519 -f ~/.ssh/odev_key -C "terraform-odev"

# 2. Set your own IP for SSH access
cp terraform.tfvars.example terraform.tfvars
curl -s https://checkip.amazonaws.com      # put this IP + /32 into terraform.tfvars

# 3. Deploy
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply

# 4. Get the server IP
terraform output web_public_ip
```

### Verification

After ~2 minutes (bootstrap time):

| URL | Expected |
|-----|----------|
| `http://<web_public_ip>/` | Website deployed from the site repo |
| `http://<web_public_ip>/durum.txt` | `kurulum tamamlandı` |

```bash
# SSH (only works from admin_cidr)
ssh -i ~/.ssh/odev_key ec2-user@$(terraform output -raw web_public_ip)
sudo cat /var/log/cloud-init-output.log   # bootstrap logs
```

### Cleanup

```bash
terraform destroy
```

> ⚠️ Running resources incur AWS charges. Always destroy when finished.

### Design decisions

- **Least-privilege SSH** – port 22 is scoped to one `/32` address; a `validation` block rejects wider CIDRs.
- **No secrets in Git** – personal IP lives in `terraform.tfvars` (git-ignored); only the SSH **public** key is uploaded; state files are never committed.
- **No hard-coded AMI** – the latest official Amazon Linux 2023 image is resolved at plan time, so the code works in any region.
- **Explicit egress rule** – Terraform removes AWS's default egress rule, so it is re-declared to let the instance install packages.
- **Ordered bootstrap** – `durum.txt` is written *after* the Git deploy so it can't be overwritten; Apache is set to UTF-8 so Turkish characters render correctly.
- **Separation of concerns** – infrastructure (this repo) and website content ([course_workshop_1](https://github.com/mkocturk/course_workshop_1)) live in separate repositories.

### Screenshots

<!-- Add your screenshots to docs/ and uncomment:
| VPC & Subnets | EC2 & Tags | durum.txt |
|---|---|---|
| ![VPC](docs/vpc.png) | ![EC2](docs/ec2-tags.png) | ![durum](docs/durum.png) |
-->

---

## 🇹🇷 Türkçe

### Proje ne yapıyor?

Bu proje **Terraform** ile AWS üzerinde uçtan uca bir altyapı kurar: özel bir VPC, 3 farklı Availability Zone'da public subnet, Internet Gateway, yönlendirme tablosu, erişimi kısıtlanmış bir Security Group ve açılışta kendini **otomatik olarak Apache web sunucusuna dönüştüren** bir EC2 instance. Web sitesi içeriği ayrı bir GitHub reposundan `git clone` ile çekilir.

### Yapılan geliştirmeler

| # | Görev | Nasıl yapıldı |
|---|-------|---------------|
| 1 | **SSH erişimini sınırlandırma** | 22 numaralı port sadece `admin_cidr` değişkenindeki tek IP'ye (`/32`) açık; 80 numaralı port herkese açık |
| 2 | **EC2 tag'leri** | `Name = terraform-odev-instance`, `Environment = training` |
| 3 | **Terraform output** | `web_public_ip` çıktısı ile IP, Console'a girmeden terminalde görülür |
| 4 | **Otomatik kurulum** | `user_data.sh` Apache ve Git kurar, siteyi GitHub'dan çeker, `durum.txt` dosyasını oluşturur |

### Kullanım

```bash
# SSH anahtarı oluştur (gizli anahtar bilgisayarından hiç çıkmaz)
ssh-keygen -t ed25519 -f ~/.ssh/odev_key -C "terraform-odev"

# Kendi IP'ni ayarla
cp terraform.tfvars.example terraform.tfvars
curl -s https://checkip.amazonaws.com      # çıkan IP'yi /32 ile terraform.tfvars'a yaz

# Kurulum
terraform init && terraform fmt && terraform validate
terraform plan
terraform apply

# Sunucu IP'si
terraform output web_public_ip
```

Yaklaşık 2 dakika sonra tarayıcıda:
- `http://<IP>/` → web sitesi
- `http://<IP>/durum.txt` → **kurulum tamamlandı**

İş bitince kaynakları sil (aksi halde ücretlendirme devam eder):
```bash
terraform destroy
```

### Neler öğrendim?

- VPC, subnet, Internet Gateway, route table ve association'ların birbiriyle ilişkisi
- Terraform'da kaynaklar arası referanslar (`aws_vpc.main.id`) ve bağımlılık sırası
- `resource` ile `data` blokları arasındaki fark (AMI'yi dinamik bulmak)
- Security Group'larda en az yetki prensibi ve egress kuralının neden gerekli olduğu
- `user_data` ile sunucunun ilk açılışta otomatik yapılandırılması
- Hassas bilgilerin (IP, state, SSH anahtarı) repoya girmemesi için `.gitignore` ve `tfvars` kullanımı
- `init → fmt → validate → plan → apply → destroy` iş akışı

---

## 🔗 Related

- Website content deployed by `user_data`: **[mkocturk/course_workshop_1](https://github.com/mkocturk/course_workshop_1)**
