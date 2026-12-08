# CometCursor ✦

macOS'ta fare imlecinin arkasında, kayan yıldız gibi kısa ve yumuşak bir beyaz ışık izi bırakan küçük bir arka plan uygulaması.

## Ne işe yarar?

- İmleci hareket ettirdikçe arkasında kuyruğa doğru incelen ve sönen kısa bir beyaz ışık huzmesi çizer.
- Tüm ekranlarda ve tüm masaüstlerinde (Spaces) çalışır, diğer pencerelerin üstünde görünür.
- Tıklamaları engellemez, imleç her zamanki gibi çalışır.
- Dock'ta görünmez, sadece menü çubuğunda küçük bir ✦ simgesi bulunur.
- Sürekli çalışır: kurulduktan sonra Mac her açıldığında kendiliğinden başlar.

## Dosyalar

| Dosya | Açıklama |
| --- | --- |
| `CometCursor.swift` | Uygulamanın tüm kaynak kodu |
| `install.sh` | Derler, kurar ve her açılışta otomatik başlayacak şekilde ayarlar |
| `README.md` | Bu dosya |

## Gereksinimler

- macOS
- Xcode Command Line Tools (kurulu değilse Terminal'de `xcode-select --install`)

## Kurulum (önerilen)

`CometCursor.swift` ve `install.sh` aynı klasördeyken Terminal'de:

```bash
bash install.sh
```

Bu komut:

1. Kodu derler ve `~/.local/bin/CometCursor` olarak kaydeder.
2. `~/Library/LaunchAgents/com.user.cometcursor.plist` dosyasını oluşturur.
3. Uygulamayı hemen başlatır.

Bundan sonra Terminal'i kapatsan da çalışmaya devam eder ve Mac'i yeniden başlatınca otomatik açılır.

## Güncelleme

Kodu değiştirdiysen veya yeni bir sürüm aldıysan aynı komutu tekrar çalıştır:

```bash
bash install.sh
```

Eski sürüm durdurulur, yenisi derlenip başlatılır.

## Kapatma

Menü çubuğundaki ✦ simgesine tıkla, **Çıkış**'ı seç. O oturum boyunca yeniden açılmaz, bir sonraki oturum açılışında yine başlar.

## Tamamen kaldırma

```bash
bash install.sh uninstall
```

Uygulamayı durdurur, otomatik başlatmayı kaldırır ve dosyaları siler.

## Sadece denemek istersen (kalıcı kurulum olmadan)

```bash
swiftc -O CometCursor.swift -o CometCursor
./CometCursor
```

Terminal'i kapatınca uygulama da kapanır.

## Ayarlar

`CometCursor.swift` dosyasının en üstündeki değerleri değiştirip `bash install.sh` ile yeniden kur:

| Değer | Ne yapar | Varsayılan |
| --- | --- | --- |
| `trailLife` | İzin ekranda kalma süresi, yani uzunluğu (saniye). Büyütürsen iz uzar. | `0.35` |
| `maxWidth` | İzin baştaki kalınlığı (piksel) | `5.0` |
| `glowBlur` | Etraftaki parıltının genişliği | `10.0` |

## Nasıl çalışır?

- Her ekran için şeffaf, tıklamayı geçiren, kenarlıksız bir pencere açılır.
- Saniyede yaklaşık 120 kez imleç konumu okunur ve kısa bir nokta listesi tutulur.
- Noktalar yumuşatılıp eğriye çevrilir, tek parça bir şerit olarak çizilir. Şerit kuyruğa doğru incelir ve saydamlaşır.
- İmleç durunca nokta listesi kısa sürede boşalır ve iz kaybolur.

## Sorun giderme

- **İz görünmüyor:** Menü çubuğunda ✦ var mı kontrol et. Yoksa `bash install.sh` komutunu tekrar çalıştır ve çıktıdaki hatalara bak.
- **`swiftc` bulunamadı:** `xcode-select --install` ile Command Line Tools'u kur.
- **Tam ekran uygulamalarda görünmüyor:** Pencere seviyesi tüm Spaces'te görünecek şekilde ayarlı. Yine de bazı özel tam ekran uygulamaları üstüne çizim yapılmasına izin vermeyebilir.
- **İz çok kalın, çok uzun veya çok soluk:** Yukarıdaki ayarlar tablosundaki değerleri değiştir.
