#!/usr/bin/env fish

set TARGET /usr/share/hplip/ui5/scandialog.py
set BACKUPS (ls -t /usr/share/hplip/ui5/scandialog.py.before-2510-*.bak 2>/dev/null)

echo "=== HPLIP Deskjet 2510 Restore ==="
echo

if not test -f "$TARGET"
    echo "HATA: $TARGET bulunamadı."
    exit 1
end

if test (count $BACKUPS) -eq 0
    echo "HATA: 2510 patch yedeği bulunamadı."
    exit 1
end

set BACKUP $BACKUPS[1]

echo "Kullanılacak yedek:"
echo "$BACKUP"
echo

read -P "Orijinal dosyaya dönmek istiyor musun? [y/N] " answer

if not string match -qi "y" -- "$answer"
    echo "İşlem iptal edildi."
    exit 0
end

set CURRENT_BACKUP "$TARGET.before-restore-"(date "+%Y%m%d-%H%M%S")".bak"

echo "Mevcut dosya yedekleniyor:"
echo "$CURRENT_BACKUP"

if not sudo cp "$TARGET" "$CURRENT_BACKUP"
    echo "HATA: Mevcut dosya yedeklenemedi."
    exit 1
end

if not sudo cp "$BACKUP" "$TARGET"
    echo "HATA: Yedek geri yüklenemedi."
    echo "Mevcut dosyanın yedeği:"
    echo "$CURRENT_BACKUP"
    exit 1
end

if not sudo python -m py_compile "$TARGET"
    echo "HATA: Geri yüklenen dosyanın Python syntax kontrolü başarısız."
    echo "Mevcut dosyanın yedeği:"
    echo "$CURRENT_BACKUP"
    exit 1
end

echo
echo "================================="
echo " ORİJİNAL DOSYA GERİ YÜKLENDİ"
echo "================================="
echo
echo "Geri yüklenen:"
echo "$BACKUP"
echo
echo "Patch'li dosyanın yedeği:"
echo "$CURRENT_BACKUP"
