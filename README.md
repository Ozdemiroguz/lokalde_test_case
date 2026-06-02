# MediFinder

Flutter ile geliştirilmiş bir **sağlık sağlayıcısı keşif akışı** — **Liste → Filtre → Detay**.
Gerçek bir backend yok: veri katmanı tamamen mock'lanmıştır, ancak **gerçek bir networking
yığınının arkasında** çalışır; böylece uygulama üretim kalitesine yakındır ve canlı bir API'ye
geçiş tek satırlıktır.

`Flutter 3 · Clean Architecture · flutter_bloc (Cubit) · sealed state · freezed +
json_serializable · easy_localization (TR/EN) · Material 3 (açık/koyu) · 92 test · 0 analyze
uyarısı`

Bu, "3 ekranlık" bir vaka çalışmasının üretim-kalitesine ne kadar yaklaştırılabileceğinin bir
örneği: sealed domain modeli, gerçek `dio` boru hattıyla mock backend, tipe-duyarlı UI, eksiksiz
loading/empty/error yönetimi, çok-katmanlı tasarım sistemi ve test kapsamı.

## 📦 İndir & İzle

| | Bağlantı |
|---|---|
| 📱 **Android APK** (kur & dene) | **[İndir](https://drive.google.com/file/d/1upAdyj8NWK-avmL77ba-_R424RlsgID1/view?usp=sharing)** |
| 🎬 **Demo video** (uygulama kaydı) | **[İzle](https://drive.google.com/file/d/1D_lbKEx9zcAp5aXoHW_VpustBzjpPKFF/view?usp=drive_link)** |
| 🖼️ **Ekran görselleri** | **[Aç](https://drive.google.com/drive/folders/1FxTpYsJLyfXebEYEhEbuEJtFLFyP_ed_?usp=sharing)** |
| 📂 **Tüm çıktılar** (APK + görseller + video) | **[Drive klasörü](https://drive.google.com/drive/folders/17EfmyMB5R2zFZgwoZxVHiWj1h2Pv-GzD?usp=sharing)** |

> APK bir Android cihaza kurulur (Ayarlar → bilinmeyen kaynaklara izin). Uygulamanın hızlı bir
> turu için demo videoyu izleyebilirsiniz.

> Görev: küçük bir "Provider (doktor / klinik / hastane) arama" akışı. Bu uygulama, brief'teki
> **"People & Places"** (İnsanlar & Mekanlar) yaklaşımını benimser — doktorlar ve kurumlar,
> birbiriyle **ilişkili** ve birinci sınıf varlıklar olarak modellenir ve sunulur.

---

## 📱 Ekranlar

| Liste | Filtre | Detay (Doktor) | Detay (Kurum) |
|:---:|:---:|:---:|:---:|
| ![Liste](docs/screenshots/list.png) | ![Filtre](docs/screenshots/filter.png) | ![Doktor Detay](docs/screenshots/detail_doctor.png) | ![Kurum Detay](docs/screenshots/detail_org.png) |

1. **Provider List** — arama alanı, tip çipleri (Tümü / Doktorlar / Kurumlar), aktif filtre
   çipleri ve sonsuz kaydırma (infinite scroll).
2. **Filter** — tam ekran: tip, ülke, şehir, çoklu kategori, minimum puan, sıralama.
3. **Provider Detail** — tipe göre özelleşen profil, iletişim, hakkında ve ilişkili sağlayıcılar.

---

## 🏛️ Mimari

**Clean Architecture, feature-first (özellik öncelikli).** Her özellik kendi
`data / domain / presentation` katmanını barındırır; gerçekten paylaşılan her şey `core/` altındadır.

> **Depo düzeni:** Bu repo bir dış kabuktur — README ve `docs/` (ekran görselleri) kökte;
> **Flutter projesinin tamamı `medifinder/` alt klasöründedir** (`cd medifinder`).

```
medifinder/                 # ← Flutter projesi (uygulama burada)
  lib/
    core/                   # katmanlar arası, özellikten bağımsız
      enums/                # ProviderCategory/Kind, OrganizationType, ProviderSort (saf, paylaşılan)
      network/              # Dio factory, ApiService, cache/retry/log interceptor'ları, mock config
      pagination/           # PaginationInfo (paylaşılan domain modeli)
      error/                # sealed Failure + exception→failure çevirici
      theme/ widgets/ localization/ ui_state/
    features/
      providers/
        data/               # DTO'lar (freezed + json_serializable), datasource, repository, mock backend
        domain/             # sealed HealthcareProvider (Doctor | Organization), filter, usecase, repo sözleşmesi
        presentation/       # cubit + sealed state, sayfalar, kart UI-modelleri, widget'lar
      settings/             # tema / dil / geliştirici mock-senaryo seçici
    app/                    # composition root, router, root shell
  test/                     # birim/entegrasyon testleri
docs/screenshots/           # README ekran görselleri (kökte)
README.md                   # (kökte)
```

**Bağımlılık kuralı** uçtan uca korunur: `presentation → domain ← data`. Domain katmanı JSON,
Dio veya Flutter bilmez; UI hiçbir zaman ham bir API alanı görmez.

### State yönetimi — `flutter_bloc` (Cubit) + Dart 3 sealed state

Her ekranın bir Cubit'i vardır ve state'i bir **sealed class**'tır
(`Initial / Loading / Success / Failure`, detay için ek olarak `NotFound`). UI bunları
**exhaustive (tüm dalları kapsayan) `switch`** ile render eder — derleyici her state'in ele
alındığını garanti eder, yani loading/empty/error/data asla yanlışlıkla atlanmaz.

### Data katmanı — gerçek yığın, sahte backend

Mock, `assets/mock/providers.json` dosyasını okuyup yanıtları tıpkı sayfalı bir arama API'si gibi
şekillendiren bir **Dio `Interceptor`**'dır. Transport katmanında durduğu için *gerçek* `dio`
boru hattı çalışır: retry, HTTP cache, loglama, hata→`Failure` çevirisi. **Canlıya geçmek tek bir
değişim noktasıdır** ([`app/app_dependencies.dart`](medifinder/lib/app/app_dependencies.dart)): `buildDio`'ya
gerçek bir `baseUrl` verip `MockInterceptor` satırını kaldırmak yeter — datasource, repository,
cubit ve UI değişmez.

- **DTO'lar** `freezed` (değer eşitliği / `copyWith`) + `json_serializable` (`fromJson`) kullanır.
  Enum alanları `@JsonValue` ile doğrudan çözülür; bilinmeyen bir değer (örn. tanımsız bir uzmanlık)
  `unknownEnumValue` yedeğiyle **çökmeden** karşılanır.
- **`providers.json` tek doğruluk kaynağıdır** — hizmetler / diller / çalışma saatleri dahil tüm
  veri oradadır; response factory yalnızca *şekillendirir* (liste vs detay) ve *ilişkileri çözer*
  (doktorun kurumu, kurumun doktor kadrosu), asla veri uydurmaz.

### Pagination (sayfalama / sonsuz kaydırma)

Liste **gerçek bir sayfalı API gibi** çalışır. İstek `page` + `limit` (20) query parametreleriyle
gider; mock interceptor `providers.json`'u **sunucu tarafında** filtreler + sıralar, sonra ilgili
dilimi keser ve yanıtı bir **`PaginationInfo` zarfıyla** (`page`, `limit`, `total`, `hasMore`) döndürür.

- `ProvidersListCubit` ilk sayfayı yükler; kullanıcı listenin sonuna yaklaşınca `loadMore()` sonraki
  sayfayı çeker ve mevcut listeye **ekler** (append). State `hasMore` / `isLoadingMore` /
  `loadMoreFailed` taşır → liste sonunda **alt skeleton**, sayfa hatasında **"tekrar dene" satırı**.
- Çift tetikleme korumalı: zaten yüklüyorken veya `hasMore == false` iken `loadMore()` **no-op**.
- Arama veya filtre değişince **page 1'e reset** edilir — kalıntı/karışık sayfa olmaz.
- Sıralama da sunucu tarafında uygulandığı için sıra **sadece yüklenen parçada değil, tüm sayfalı
  sonuçta** doğru kalır (bkz. "Sunucu-tarafı sıralama").

### People & Places (modelleme kararı)

`HealthcareProvider` bir **sealed type**'tır → `Doctor` | `Organization`. Ortak bir çekirdeği
(kimlik, konum, iletişim, zengin detay) paylaşır ve kendi alanlarını eklerler (doktorun uzmanlığı /
deneyimi / çalıştığı kurum; kurumun tipi / bölümleri / doktor kadrosu). İkisi **id ile ilişkilidir**
ve hafif referanslara çözülür; böylece **doktor → kurum → başka doktor → …** şeklinde sınırsız
gezinebilirsiniz. (Doktor detayındaki "Çalıştığı kurum" kartı ve kurum detayındaki "Doktor
kadrosu" yukarıdaki detay ekranlarında görülebilir.)

### Navigation

Saf Flutter `Navigator` + adlandırılmış route'lar (`onGenerateRoute`) — ekstra paket yok. Alt
sekmeler (Home / Settings) bir kabuk widget'ında; Filtre ve Detay üste **push** edilir. Detay,
route argümanı olarak yalnızca **id** (+ skeleton için tip ipucu) alır → derin-link uyumlu ve
ilişki kartlarından sınırsız push'a izin verir. Navigasyon mantığı `provider_detail_navigation.dart`
gibi küçük yardımcılarda toplanır, sayfalara dağılmaz.

### Component yapısı & yeniden kullanılabilirlik

UI, sıfırdan kurulmuş küçük bir **tasarım sistemi** üzerine oturur — Material widget'larını her ekranda
elle stillemek yerine, paylaşılan bileşenler tek kez tanımlanıp her yerde tekrar kullanılır:

- **Tasarım token'ları** `ThemeExtension` olarak (`AppSpacing`, `AppColors`, `AppElevation`) →
  `context.spacing` / `context.colors` / `context.text` ile **39 dosyada** sızıntısız erişilir;
  sihirli sayı/hardcoded renk yok, açık/koyu tema bedavaya gelir.
- **Paylaşılan bileşenler** (`core/widgets`, 13 adet) gerçekten tekrar kullanılıyor:
  `AppCard` **10**, `Skeleton` **7**, `AppButton` **5**, `SectionHeader` **4** farklı yerde —
  ayrıca `AppChip`, `AppAvatar`, `AppSnackbar`, `AppEmptyView`, `AppErrorView`,
  `AppSelectableChip`, `AppSegmentedToggle`, `AppDropdownField`.
- **Bileşim (composition) > kalıtım**: kartlar veriyi entity'den değil, küçük **UI-modellerinden**
  alır (`DoctorCardModel` / `OrganizationCardModel`); böylece *aynı kart* hem tam liste verisini hem
  hafif bir ilişki referansını render eder — kopya-kart yok.
- **Tek sorumluluk**: her bileşen kendi dosyasında (`const StatelessWidget`); reusable parça bir
  "helper method" değil, gerçek bir widget — Flutter'ın yeniden-çizim/`const` optimizasyonlarından
  yararlanır.

### Önemli teknik kararlar (neden böyle?)

| Karar | Neden |
|---|---|
| **Cubit (Bloc değil)** | Akış olay-güdümlü değil; Cubit daha az tören, sealed state ile exhaustive `switch` yeterli. |
| **Sealed state + entity** | Derleyici loading/empty/error/data dallarının hepsini zorlar — state atlanamaz; `Doctor`/`Organization` ayrımı tip-güvenli. |
| **Mock = Dio interceptor** | Repository'yi fake'lemek yerine transport katmanında taklit → gerçek `dio`/retry/cache/hata zinciri çalışır, canlıya geçiş tek satır. |
| **freezed + json_serializable** | DTO eşitliği/`fromJson` codegen; enum'lar `@JsonValue` + `unknownEnumValue` ile çökmeden çözülür. |
| **Kart UI-modelleri** | Kartlar entity değil `DoctorCardModel`/`OrganizationCardModel` alır → liste verisi de hafif ref de aynı kartı besler, sahte entity yok. |
| **Sunucu-tarafı sıralama** | Sayfalı/infinite-scroll listede sort'un client'ta yapılması global sırayı bozar; bu yüzden query param. |
| **Minimum paket** | Result/Failure, value object, shimmer, navigasyon elle yazıldı; paket yalnızca gerçekten gerektiğinde (dio, freezed, bloc...). |

> Bu README, case'in **"Dikkat Ettiğimiz Noktalar"** maddelerini doğrudan karşılar: kod
> organizasyonu (Clean Arch), reusable component (kart/UI-model/`core/widgets`), navigation (yukarı),
> state yönetimi (Cubit + sealed), null/eksik veri & loading/empty/error (aşağıdaki bölümler), UX
> (animasyonlar/skeleton), okunabilirlik (tek-sorumluluk dosyalar + 92 test).

---

## ✨ Öne çıkan özellikler

### Sağlam UI state'leri

**Loading — piksel uyumlu skeleton'lar** (saf-Dart shimmer). Skeleton, gerçek içerikle birebir
aynı düzende olduğundan veri gelince zıplama olmaz; üstelik **sağlayıcı tipine göre şekillenir** —
doktor detayı yüklenirken avatar yeri **yuvarlak**, kurum detayında **köşeli** shimmer gösterilir
(liste kartından gelen tip ipucuyla, veri gelmeden önce).

| Liste skeleton | Doktor detayı (yuvarlak shimmer) | Kurum detayı (köşeli shimmer) |
|:---:|:---:|:---:|
| ![Liste loading](docs/screenshots/loading_list.png) | ![Doktor skeleton](docs/screenshots/loading_detail.png) | ![Kurum skeleton](docs/screenshots/loading_detail_org.png) |

**Empty — duruma göre ayrışır**

| Sonuç yok (arama/filtre) + Temizle | Hiç veri yok + Yenile |
|:---:|:---:|
| ![Empty sonuç](docs/screenshots/state_empty.png) | ![Empty veri](docs/screenshots/empty_nodata.png) |

- *"Aramana/filtrene uygun sonuç yok"* (**Temizle** önerir) ile *"hiç veri yok"* (**Yenile** önerir)
  durumlarını ayırır; farklı mesaj, farklı aksiyon.

**Error — hata tipine göre özel mesaj + Tekrar dene**

| Çevrimdışı | Sunucu hatası | Zaman aşımı |
|:---:|:---:|:---:|
| ![Offline](docs/screenshots/error_offline.png) | ![Server](docs/screenshots/error_server.png) | ![Timeout](docs/screenshots/error_timeout.png) |

- Beş tipli hata (ağ / sunucu / zaman aşımı / bulunamadı / bilinmeyen), her biri kendi ikon ve
  mesajıyla; **Tekrar dene** aynı sorguyu yeniden çalıştırır. 404 ayrı ele alınır (retry yok).
- **Null / eksik veri** → her opsiyonel alan zarifçe ele alınır: eksik puan/foto/iletişim
  gösterilmez, bozuk görsel URL'i placeholder'a düşer, bağımsız doktorda "çalıştığı kurum" bölümü
  gizlenir, boş kadrolu kurumda kadro bölümü gizlenir. Hiçbir şey yarım gösterilmez.

### Arama, filtre & sıralama

| Aktif filtre çipleri (tek tek ✕) | Filtre paneli | Arama |
|:---:|:---:|:---:|
| ![Aktif filtreler](docs/screenshots/active_filters.png) | ![Filtre paneli](docs/screenshots/filter.png) | ![Arama](docs/screenshots/search.png) |

- **Aktif filtre çipleri**: uygulanan her filtre liste üstünde ayrı bir çip olarak görünür ve
  **tek tek ✕ ile kaldırılabilir**; "Tümünü temizle" hepsini sıfırlar.
- Debounce'lu arama (400 ms) + **request-id koruması**; yavaş gelen eski bir yanıt yeni sorgunun
  sonucunu asla ezemez (titreme/eski sonuç yok).
- Çoklu kategori **VEYA (OR)** mantığıyla; bir kurumu **bölümlerinden** de eşler.
- Sıralama (puan / isim) **sunucu tarafında** (mock'ta) uygulanır; böylece sayfalı, sonsuz
  kaydırılan listede de doğru kalır — sadece yüklenen parçada değil.

### Tipe göre sunum

- Doktorlar için **kompakt, yuvarlak avatarlı** kart; kurumlar için **kapak görselli "mekan"
  banner'ı** (tip rozeti + kapasite).
- Tipe göre değişen **istatistik şeridi** ve **bölüm sıralaması**; bir kurumdan randevu alırken
  önce *hangi doktor* sorulur.
- Kartlar özel **UI modelleriyle** beslenir (`DoctorCardModel` / `OrganizationCardModel`); aynı
  kart, hem tam liste verisini hem hafif bir ilişki referansını varlık uydurmadan render eder.

### Küçük ama özenli dokunuşlar

| Puan ver (yıldız girişi) | Onay snackbar'ı | Tam ekran görsel |
|:---:|:---:|:---:|
| ![Puan ver](docs/screenshots/rate.png) | ![Snackbar](docs/screenshots/snackbar.png) | ![Tam ekran](docs/screenshots/fullscreen_image.png) |

- Avatar için **Hero** geçişi (liste → detay), **kademeli (staggered)** liste girişi (yalnızca ilk
  ekran dolusu — hızlı kaydırmada boş kart görünmez), animasyonlu yıldız puanlama girişi,
  fade-through tam ekran görsel görüntüleyici, animasyonlu kart-stili snackbar'lar, kayan
  segmented toggle.
- **Lokalizasyon** (Türkçe / İngilizce) `easy_localization` ile; UI ham anahtar tutmaz — her metin
  merkezi bir `AppStrings` kayıt defterinden geçer.
- **Tema**: Material 3 `ColorScheme.fromSeed`, saf-Dart tasarım token'ları (boşluk / renk /
  yükseklik) `ThemeExtension` olarak, açık/koyu, açılışlar arasında **kalıcı**.
- **Ayarlar → Geliştirici**: mock backend senaryosunu çalışma anında değiştir — loading, slow,
  empty, ağ/sunucu/zaman aşımı hatası ve **flaky** (ilk çağrı başarısız, retry başarılı) — böylece
  her UI state cihaz üzerinde denenir. Ayrıca her ekran state'ini önizlemek için **yalnızca
  debug'da görünen bir FAB**.
- **Mock aksiyonlar** (favori / puan ver / randevu al) onay snackbar'larıyla — net biçimde yalnızca
  yerel.

| Kurumdan randevu → doktor seç | Ayarlar | Geliştirici mock senaryoları |
|:---:|:---:|:---:|
| ![Doktor seç](docs/screenshots/pick_doctor.png) | ![Ayarlar](docs/screenshots/settings.png) | ![Mock senaryo](docs/screenshots/dev_scenarios.png) |

### Tema (açık / koyu) & Lokalizasyon (TR / EN)

Material 3 + tasarım token'ları her iki temada tutarlı; dil ve tema **Ayarlar**'dan değişir ve
açılışlar arasında kalıcıdır.

| Liste — Koyu | Liste — Açık | Liste — Türkçe | Detay — Türkçe/Açık |
|:---:|:---:|:---:|:---:|
| ![Koyu](docs/screenshots/list.png) | ![Açık](docs/screenshots/list_light.png) | ![Türkçe](docs/screenshots/list_turkish.png) | ![Detay TR](docs/screenshots/detail_turkish.png) |

> _Türkçe ayarlar ekranı:_ ![Ayarlar TR](docs/screenshots/settings_turkish.png)

---

## 🔌 Offline / retry

- Elle yazılmış `RetryInterceptor` yalnızca bağlantı/zaman aşımı hatalarını yeniden dener
  (4xx/5xx'i asla).
- `dio_cache_interceptor` ile HTTP cache: `CachePolicy.request` → başarılı GET yanıtları normalde
  önbelleğe alınır ve sunucunun `Cache-Control` (`max-age`) izni dahilinde cache'ten servis edilir.
  Ek olarak `hitCacheOnNetworkFailure` (ağ koparsa) ve `hitCacheOnErrorCodes: [500,502,503,504]`
  (sunucu hatasında) önbellekteki veriyi düşürerek hafif offline/dayanıklılık sağlar.
  Geliştirici senaryosu değişince cache temizlenir, böylece eski bir başarı yeni seçilen
  hatayı/boş'u maskeleyemez.
- `flaky` senaryosu retry yolunu uçtan uca gösterir.

Mock, gerçek bir API gibi davranır ve her istek `dio` boru hattından geçer — loglama
interceptor'ı istekleri/yanıtları (durum, gecikme, sayfalama, cache-hit, hata senaryoları) konsola
yazar:

![Network log](docs/screenshots/debug_log.png)

---

## ✅ Testler

Çalıştır: `flutter test` — **92 test**, hepsi yeşil (21 test dosyası, dört katmana yayılı). Kapsam,
en çok kırılma riski olan mantığa ve her UI state'ine odaklanır:

**Data katmanı**
- **Mock backend, uçtan uca** (`mock_interceptor_test.dart`, 17 test): gerçek `Dio` + interceptor,
  gerçek JSON üzerinde — liste parse, tip filtresi, çoklu-kategori, min-puan, **sıralama**,
  sayfalama, empty senaryosu, detay zenginleştirme, kadro çözümü, 404. (Gerçek bir
  sıralama-büyük/küçük-harf regresyonunu bu suite yakaladı.)
- **DTO ↔ entity** (`provider_dto_test.dart`): doktor/kurum eşleme, ilişki ref'leri, savunmacı null
  yönetimi, bilinmeyen-enum yedeği. + **pagination zarfı** + **repository** (DioException→Failure).
- **Networking** (`api_service_test.dart`, `retry_interceptor_test.dart`): JSON parse, yalnızca
  bağlantı/timeout'ta retry.

**Domain & state**
- **Filtre mantığı** (`provider_filter_test.dart`, 12 test): tip, çoklu-kategori OR, kurum-bölüm
  eşleşmesi, min-puan, `hasAnyCriteria`, kopya/temizle yardımcıları.
- **Cubit** (liste & detay): loading→success/failure, sayfa ekleme, aynı filtrede tekrar-çekmeme,
  eski-yanıt-ezmeme (request-id / race).
- **UI modelleri** (`card_models_test.dart`): `fromDoctor`/`fromOrganization`/`fromRef` eşlemesi,
  eksik alanların gizlenmesi.

**Presentation (widget testleri)**
- Liste / filtre / detay **sayfaları**, **kartlar**, detay aksiyonları (rate/book), **navigasyon**,
  **settings** ekranı — gerçek widget ağacında loading/empty/error/data render'ı ve etkileşim.

**Çapraz kesit**
- **Tema** (`app_theme_test.dart`), **lokalizasyon varlıkları** (TR/EN anahtar tutarlılığı),
  **router** ve **app smoke** testi.

Ayrıntılı strateji ve backlog için: [medifinder/TEST_PLAN.md](medifinder/TEST_PLAN.md).

---

## 🧰 Teknoloji

- Flutter / Dart 3 (SDK `^3.12.0`)
- `flutter_bloc` (Cubit) · `dio` + `dio_cache_interceptor` · `freezed` + `json_serializable`
- `easy_localization` · `shared_preferences` · `cached_network_image` · `url_launcher`
- Testler: `flutter_test` + `bloc_test`

Bağımlılıklar bilinçli olarak minimumda tutulmuştur — saf-Dart elle yazılmış kod (Result/Failure,
değer nesneleri, shimmer, navigasyon) bir paket çekmeye tercih edilmiştir.

---

## ▶️ Çalıştırma

> Flutter projesi `medifinder/` alt klasöründedir.

```sh
cd medifinder
flutter pub get
dart run build_runner build      # DTO'lar için *.freezed.dart / *.g.dart üretir
flutter run
```

Doğrulama:

```sh
cd medifinder
dart format lib test
flutter analyze                  # 0 sorun
flutter test                     # 92 test geçer
```
