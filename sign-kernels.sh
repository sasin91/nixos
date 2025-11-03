#!/usr/bin/env bash
set -e

for k in /boot/vmlinuz-linux*; do
    sbsign \
      --key /etc/secure-boot/MOK.key \
      --cert /etc/secure-boot/MOK.crt \
      --output "${k}.signed" "$k"
    mv "${k}.signed" "$k"
done
