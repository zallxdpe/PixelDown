#!/system/bin/sh
# Pastikan config terbaca dan catat status boot
MODDIR=${0%/*}
chmod 644 "$MODDIR/config.prop" 2>/dev/null
echo "$(date) PixelDown service started" >> "$MODDIR/boot.log"
# service.sh dijalankan sekali di boot; tidak perlu loop
