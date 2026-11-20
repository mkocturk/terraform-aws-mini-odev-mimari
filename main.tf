# Terraform'un hangi eklentiyi (provider) indireceğini söyler.
# "terraform init" bu bloğa bakarak AWS eklentisini indirir.
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws" # Resmî AWS provider'ı (registry.terraform.io)
    }
  }
}

# AWS'ye nasıl bağlanılacağını belirtir.
# Kimlik bilgileri "aws configure" ile kaydedilen ~/.aws/credentials dosyasından okunur.
provider "aws" {
  region = "eu-central-1" # Frankfurt — tüm kaynaklar bu bölgede oluşur
}
