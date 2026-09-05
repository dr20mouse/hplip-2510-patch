# HPLIP HP Deskjet 2510 Fix

HPLIP `hp-uiscan` uygulamasında HP Deskjet 2510 series
tarayıcısının "Device not connected" olarak görünmesi sorununu düzeltir.

## Test Edilen Sistem

- OS: CachyOS
- HPLIP: 3.26.4
- SANE: 1.4.0
- Python: 3.14
- Cihaz: HP Deskjet 2510 series
- Bağlantı: USB

## Sorunun Özeti

SANE cihazı doğru şekilde algılıyordu:

    scanimage -L

HPLIP USB probe da cihazı algılıyordu:

    hp-probe -b usb

Komut satırından tarama da başarılıydı:

    hp-scan

Ancak:

    hp-uiscan

GUI içerisinde cihazı desteklenen cihazlar arasında görmediği için
"Device not connected" mesajı gösteriyordu.

## Çözüm

`scandialog.py` içerisine HP Deskjet 2510 için:

- `Deskjet_2510_series` cihaz keşfi
- `Deskjet_2510_series -> 2510` cihaz eşlemesi
- Flatbed desteği
- Flatbed'in varsayılan kaynak olarak seçilmesi
- Multi-pick özelliğinin devre dışı bırakılması

eklendi.

## Patch

Ana patch dosyası:

    deskjet-2510-hplip.patch

Patch, orijinal HPLIP `scandialog.py` dosyası ile çalışan
2510 destekli sürüm arasındaki farktan oluşturulmuştur.

Patch'in uygulanabilirliği test edilmiştir:

    patch --dry-run

Gerçek uygulama da test edilmiş ve Python syntax kontrolü başarılı olmuştur.

## Patch'i Uygulama

Öncelikle HPLIP güncellemesinden sonra `hp-uiscan` tekrar
"Device not connected" gösterirse:

    ./apply-2510-patch.fish

Script:

1. Hedef dosyanın mevcut olduğunu kontrol eder.
2. Patch'in dry-run kontrolünü yapar.
3. Mevcut `scandialog.py` dosyasını tarihli olarak yedekler.
4. Patch'i uygular.
5. Python syntax kontrolü yapar.
6. Deskjet 2510 desteğini doğrular.

Patch yeni HPLIP sürümüne uyumlu değilse dosyayı değiştirmez.

## Geri Alma

Patch uygulandıktan sonra geri dönmek gerekirse:

    ./restore-2510.fish

Restore scripti en son oluşturulan 2510 yedeğini kullanır.

Restore işleminden önce mevcut dosyayı da ayrıca yedekler.

## Manuel Patch

Gerekirse:

    sudo patch /usr/share/hplip/ui5/scandialog.py \
        deskjet-2510-hplip.patch

## Syntax Kontrolü

    sudo python -m py_compile \
        /usr/share/hplip/ui5/scandialog.py

## Test

    hp-uiscan

HP Deskjet 2510 cihazı görünmeli ve Source bölümünde
Flatbed seçili olmalıdır.

## Önemli

HPLIP güncellendiğinde paket yöneticisi `scandialog.py`
dosyasının üzerine yazabilir.

Patch yeni HPLIP sürümüne uygulanamıyorsa zorla uygulanmamalıdır.

Önce yeni `scandialog.py` incelenmeli ve gerekirse patch
güncellenmelidir.
