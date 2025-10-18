#!/bin/bash
# conotify.sh - A script to update DNS records with the current public IP address.
# Requires conoha-dns command line tool.
# https://github.com/haturatu/conoha-dns
#
# Usage: ./conotify.sh <domain> <subdomain>
# Example: ./conotify.sh example.com www
# ルートドメインを指定する場合は、subdomainに"@"を指定します。
# ./conotify.sh example.com "@"
# 
# このスクリプトによって自宅サーバーのIPアドレスが変更された際に、ConoHa DNSのAレコードを自動的に更新できます。
# 自宅にWireGuard VPNサーバーを立てている場合等、外出先から自宅サーバーに接続するために便利です。
# あなたが特定されにくいように、対象ドメインでホストしているサービスがないドメインを使用することをお勧めします。

endpoints=(
  "https://inet-ip.info"
  "https://ifconfig.me"
  "https://api.ipify.org"
)

if ! command -v conoha-dns &> /dev/null; then
    echo "conoha-dns could not be found. Please install it first."
    exit 1
fi

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <domain> <>subdomain>"
    exit 1
fi

DOMAIN="$1"
SUBDOMAIN="$2"

ip=""

auth_conoha() {
  conoha-dns --auth || return 1
  conoha-dns -l || conoha-dns --renew || return 1
}

public_ip() {
  for url in "${endpoints[@]}"; do
    echo "Trying $url..."
    ip=$(curl -fs "$url")
    if [ $? -eq 0 ] && [ -n "$ip" ]; then
      echo "Success: $ip"
      break
    else
      echo "Failed: $url"
    fi
  done
}

add_dns_rr() {
  if [ "$SUBDOMAIN" = "@" ]; then
    SUBDOMAIN=""
  fi

  conoha-dns -l "$DOMAIN" | grep -e "$SUBDOMAIN" -e A > /dev/null 2>&1 && {
    echo "レコードが存在します。更新を試みます。:$SUBDOMAIN.$DOMAIN"
    update_dns_rr || return 1
    return 0
  }
}

update_dns_rr() {
  RR_ID=$(conoha-dns -l "$DOMAIN" | grep "$SUBDOMAIN" | awk '{print $1}')
  if [ -z "$RR_ID" ]; then
    echo "なんだか、レコードが見つからないにょ。。。:$SUBDOMAIN.$DOMAIN"
    return 1
  fi

  grep -qi "$ip" <<< "$(conoha-dns -l "$DOMAIN" | grep -e "$RR_ID" -e "$SUBDOMAIN" -e "$ip")" && {
    echo "IPアドレスは変更されていません。:$ip"
    return 0
  }
  
  conoha-dns -l "$DOMAIN" | grep "$SUBDOMAIN" | awk '{print $1}' | xargs -I {} conoha-dns -ur "$DOMAIN" {} --new-data "$ip" || return 1
}

auth_conoha || { echo "認証に失敗しました。正しく設定されていないようです。"; exit 1; }
public_ip || { echo "パブリックIPアドレスの取得に失敗しました。"; exit 1; }
add_dns_rr || { echo "DNSレコードの追加/更新に失敗しました。"; exit 1; }
