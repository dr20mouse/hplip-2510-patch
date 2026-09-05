#!/usr/bin/env fish

set TARGET /usr/share/hplip/ui5/scandialog.py
set PATCH (dirname (status --current-filename))/deskjet-2510-hplip.patch

echo "=== HPLIP Deskjet 2510 Patch ==="
echo

if not test -f "$TARGET"
    echo "HATA: $TARGET bulunamadı."
    exit 1
end

if not test -f "$PATCH"
    echo "HATA: $PATCH bulunamadı."
    exit 1
end

if grep -q "Deskjet_2510_series" "$TARGET"
    echo "2510 desteği zaten mevcut."
    echo "Patch uygulanmadı."
    exit 0
end

echo "Patch dry-run kontrolü yapılıyor..."

if not sudo patch --dry-run "$TARGET" "$PATCH"
    echo
    echo "HATA: Patch bu HPLIP sürümüne temiz şekilde uygulanamıyor."
    echo "Dosya DEĞİŞTİRİLMEDİ."
    exit 1
end

echo
echo "Dry-run başarılı."

set BACKUP "$TARGET.before-2510-"(date "+%Y%m%d-%H%M%S")".bak"

echo "Yedek oluşturuluyor:"
echo "$BACKUP"

if not sudo cp "$TARGET" "$BACKUP"
    echo "HATA: Yedek oluşturulamadı."
    exit 1
end

echo
echo "Patch uygulanıyor..."

if not sudo patch "$TARGET" "$PATCH"
    echo "HATA: Patch uygulanamadı."
    echo "Yedek: $BACKUP"
    exit 1
end

echo
echo "Python syntax kontrolü..."

if not sudo python -m py_compile "$TARGET"
    echo "HATA: Python syntax kontrolü başarısız."
    echo "Yedek: $BACKUP"
    exit 1
end

if not grep -q "Deskjet_2510_series" "$TARGET"
    echo "HATA: 2510 desteği doğrulanamadı."
    echo "Yedek: $BACKUP"
    exit 1
end

echo
echo "================================="
echo " PATCH BAŞARIYLA UYGULANDI"
echo "================================="
echo
echo "Yedek:"
echo "$BACKUP"
echo
echo "Python syntax: OK"
echo "Deskjet 2510: OK"
