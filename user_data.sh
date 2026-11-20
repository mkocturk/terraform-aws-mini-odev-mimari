#!/bin/bash
# EC2 ilk açılışta root olarak çalışır (sudo gerekmez).
# Çıktılar EC2 içinde /var/log/cloud-init-output.log dosyasına yazılır.

# 1) Paketleri kur: Apache (httpd) ve Git
dnf update -y
dnf install -y httpd git

# 2) Apache'yi başlat ve açılışta otomatik başlamasını sağla
systemctl start httpd
systemctl enable httpd

# 3) Git ile web sitesi dosyalarını çek
#    Eğitimde kullanılan repo adresini REPO_URL'e yaz. Boş bırakılırsa bu adım atlanır.
REPO_URL="https://github.com/mkocturk/course_workshop_1.git"
if [ -n "$REPO_URL" ]; then
  git clone "$REPO_URL" /tmp/site
  cp -r /tmp/site/* /var/www/html/
fi

# 4) Türkçe karakterler (ı) tarayıcıda bozuk görünmesin
echo "AddDefaultCharset UTF-8" > /etc/httpd/conf.d/charset.conf
systemctl restart httpd

# 5) GÖREV 4: durum dosyası (en sonda, başka adım üzerine yazmasın diye)
echo "kurulum tamamlandı" > /var/www/html/durum.txt

# 6) Yetki ayarları: dosyaların sahibi Apache kullanıcısı olsun
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html
