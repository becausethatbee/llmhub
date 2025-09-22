#!/bin/bash

# generate-ssl.sh - Генерация самоподписанных SSL сертификатов для LLM HUB

echo "Генерация SSL сертификатов для LLM HUB..."

# Создание директории для SSL
mkdir -p ssl

# Переход в директорию SSL
cd ssl

# Генерация приватного ключа
echo "Генерация приватного ключа..."
openssl genrsa -out private.key 2048

# Генерация запроса на сертификат (CSR)
echo "Генерация CSR..."
openssl req -new -key private.key -out certificate.csr -subj "/C=RU/ST=State/L=City/O=LLM HUB/OU=IT Department/CN=84.21.191.54"

# Генерация самоподписанного сертификата
echo "Генерация самоподписанного сертификата..."
openssl x509 -req -days 365 -in certificate.csr -signkey private.key -out certificate.crt

# Создание конфигурации с альтернативными именами
cat > certificate.conf <<EOF
[req]
default_bits = 2048
prompt = no
distinguished_name = req_distinguished_name
req_extensions = v3_req

[req_distinguished_name]
C = RU
ST = State
L = City
O = LLM HUB
OU = IT Department
CN = 84.21.191.54

[v3_req]
basicConstraints = CA:FALSE
keyUsage = nonRepudiation, digitalSignature, keyEncipherment
subjectAltName = @alt_names

[alt_names]
DNS.1 = localhost
DNS.2 = llmhub.local
IP.1 = 127.0.0.1
IP.2 = 84.21.191.54
EOF

# Перегенерация сертификата с альтернативными именами
echo "Перегенерация сертификата с SAN..."
openssl req -new -key private.key -out certificate.csr -config certificate.conf
openssl x509 -req -days 365 -in certificate.csr -signkey private.key -out certificate.crt -extensions v3_req -extfile certificate.conf

# Установка корректных прав
chmod 600 private.key
chmod 644 certificate.crt

# Очистка временных файлов
rm certificate.csr certificate.conf

echo "SSL сертификаты созданы:"
echo "- private.key (приватный ключ)"
echo "- certificate.crt (сертификат)"
echo ""
echo "ВНИМАНИЕ: Это самоподписанные сертификаты для разработки."
echo "Для продакшена используйте сертификаты от доверенного CA (Let's Encrypt, Cloudflare и т.д.)"
echo ""

# Показать информацию о сертификате
echo "Информация о сертификате:"
openssl x509 -in certificate.crt -text -noout | grep -A1 "Subject:"
openssl x509 -in certificate.crt -text -noout | grep -A3 "Subject Alternative Name"

cd ..
