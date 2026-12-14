# NovaStore — Mini Katalog Uygulaması

## Kısa Açıklama

**NovaStore**, Flutter ile geliştirilmiş çalışan bir **Mini Katalog Uygulaması**dır. Uygulama ürün verilerini canlı olarak `https://fakestoreapi.com/products` API'sinden çeker; kategori tanımları, mağaza bilgileri ve çevrimdışı yedek ürün verisi için yerel JSON asset'lerinden yararlanır.

### Öne Çıkan Özellikler

- **3 Ekranlı Yapı:** Ana Sayfa (`HomeScreen`) → Ürün Listesi (`ProductListScreen`) → Ürün Detayı (`ProductDetailScreen`)
- **Sayfa Geçişleri ve Route Arguments:** `Navigator.pushNamed`, `onGenerateRoute` ve `ModalRoute.of(context)?.settings.arguments` ile tipli argüman aktarımı (`ProductListArguments`, `ProductDetailArguments`)
- **GridView Kart Tabanlı Tasarım:** `GridView.builder` ve özel `ProductCard` bileşeni ile responsive kart düzeni
- **Canlı API Entegrasyonu:** `https://fakestoreapi.com/products` üzerinden ürün çekme ve ağ hatası durumunda `assets/data/products_fallback.json` yedekleme desteği
- **Basit State Güncellemeleri:** Arama, kategori/favori filtreleme, ürün detayında adet artırma/azaltma (`setState`) ile sepet ve favori durumu güncelleme (`CatalogState`)
- **Asset Yönetimi:** Yerel görseller (`assets/images/`) ve yerel JSON dosyaları (`assets/data/`)

---

## Kullanılan Flutter Sürümü

- **Flutter:** `3.50.1` (`channel stable`)
- **Dart SDK:** `3.14.0`

---

## Klasör Yapısı

```text
assets/
  data/
    categories.json           # Mağaza başlıkları ve kategori tanımları
    products_fallback.json    # Çevrimdışı durumlar için yerel ürün JSON yedeği
  images/
    hero_banner.png           # Ana sayfa banner görseli
    store_logo.png            # Mağaza logosu
    placeholder_product.png   # Ağ görseli yüklenemediğinde kullanılan yedek görsel
lib/
  app/
    app.dart                  # MaterialApp, tema ve onGenerateRoute yapılandırması
    routes.dart               # Rota sabitleri ve Route Arguments sınıfları
  models/
    category_item.dart        # Kategori ve mağaza yapılandırma modelleri
    product.dart              # Ürün ve değerlendirme (rating) modelleri
  screens/
    home_screen.dart          # Ana sayfa
    product_list_screen.dart  # Ürün listesi (GridView + arama/filtre)
    product_detail_screen.dart# Ürün detayı (adet seçimi + sepete ekleme)
  services/
    asset_service.dart        # Yerel JSON asset okuyucu
    product_service.dart      # FakeStoreAPI HTTP istemcisi
  state/
    catalog_state.dart        # Sepet ve favoriler için basit state yönetimi
  widgets/
    cart_action_button.dart   # Sepet sayacı rozetli AppBar butonu
    cart_bottom_sheet.dart    # Sepet özet penceresi
    category_card.dart        # Ana sayfa kategori kartı
    product_card.dart         # GridView ürün kartı
    product_image.dart        # Yerel yedek görselli ağ görseli bileşeni
  main.dart                   # Uygulama giriş noktası
```

---

## Çalıştırma Adımları

1. **Bağımlılıkları yükleyin:**
   ```bash
   flutter pub get
   ```

2. **Kod analizini ve testleri çalıştırın:**
   ```bash
   flutter analyze
   flutter test
   ```

3. **Uygulamayı başlatın** (bir emülatör, fiziksel cihaz veya desteklenen masaüstü/web hedefi bağlıyken):
   ```bash
   flutter run
   ```
