# MediFinder — Proje Planı ve Kararlar

> Bu dosya, kod yazımından önce sabitlenen mimari ve teknik kararları içerir.
> Araştırma temeli: kök dizindeki `docs/research/` (clean-architecture-bloc,
> state-management, dependency-policy, design-system, localization, networking-mock-api).
> Kod yalnızca buradaki kararlar onaylandıkça yazılır.
>
> **KOD SEVİYESİ KURALI:** Satır/API/widget detaylarına önceden karar verilmez. Kod yazma
> anında **o an için güncel Flutter best practice** uygulanır; Flutter'ın güncel yapıları ve
> yeni güncellemeleri (yeni API'ler, deprecation'lar, idiomatic kalıplar — ör. `withOpacity`→
> `withValues`, `MaterialStateProperty`→`WidgetStateProperty`) **kod anında doğrulanır.** Bu
> dosyadaki kararlar mimari/yapı seviyesindedir; satır seviyesi güncellik kod anında ele alınır.
> Hedef sürüm: Flutter 3.44.0 / Dart 3.12.0.
>
> **KOD ORGANİZASYON KURALI** (kaynakla doğrulandı): (1) Her ana class kendi dosyasında
> (`lowercase_with_underscores.dart`), dosyalar küçük/odaklı. (2) Sealed class + variant'ları
> **aynı dosyada** (Dart dil kuralı; exhaustiveness). (3) Cubit/Bloc ile state **ayrı dosyada**.
> (4) Reusable UI = ayrı **`const StatelessWidget`** class'ı, `Widget _buildXxx()` helper method
> DEĞİL (resmi Flutter perf tavsiyesi). (5) Küçük private helper class / enum ana class ile
> aynı dosyada kalabilir.

## 1. Amaç ve kapsam

MediFinder mobile engineer case study: Flutter ile **3 ekranlı** sağlık sağlayıcısı
(doktor / klinik / hastane) arama akışı — **List → Filter → Detail**.

- Backend yok → tüm veri **mock data** (yerel JSON asset).
- Teslim: public GitHub repo + README. Süre: 48 saat.
- Değerlendirme kriterleri: kod organizasyonu, reusable component, navigation,
  **state yönetimi**, **null / eksik veri**, **loading / empty / error state**, UX, okunabilirlik.
- Bonus: test, offline / retry, kısa ekran kaydı.

> Terminoloji: case'deki **"Provider" = doktor/klinik/hastane** (domain entity'si),
> `provider` paketi DEĞİL. Entity adı `HealthcareProvider`.

## 2. Sabitlenen kararlar

| Konu | Karar |
|---|---|
| Mimari | Clean Architecture, **feature-first**. Her feature kendi `data/domain/presentation`'ını barındırır; sadece paylaşılan altyapı `core/`'da. Feature'lar: **`providers`** (List+Filter+Detail — aynı entity → tek feature) + **`settings`** (ayarlar/profil — sadece presentation). Katmanlar `presentation → domain ← data` |
| State management | `flutter_bloc` — **Cubit** |
| State modeli | Dart 3 **`sealed class`** (Initial / Loading / Success / Failure), UI'da exhaustive `switch` |
| Arama / filtre | **Servisten (API) her sorgu** — her arama/filtre değişiminde dio çağrısı, server-side filtre+pagination simülasyonu, Loading→Success/Failure görünür |
| Networking | **Gerçek API servisi `dio` ile** (`ApiClient`, `RemoteDataSource`, DTO). Arkasında **`MockInterceptor`** asset JSON'dan cevap döner (latency/status/pagination/filtre). Domain dio-free. Bkz. `docs/research/networking-mock-api.md` |
| Mock senaryolar | `MockScenario` enum (success/empty/slow/networkError/serverError/timeout/flaky) + `MockConfig` holder (DI). **In-app debug menü** + testten değiştirilebilir |
| Use-case | **`GetProviders(filter, page)`** + **`GetProviderById(id)`** |
| Filter ekranı | **Tam sayfa (ayrı route)** — case'in "3 ekran (List/Filter/Detail)" tanımına birebir. List'ten `Navigator.push`; ülke/şehir/kategori seç → **Uygula** → `Navigator.pop(filter)` → liste yeniden sorgular. **Temizle** butonu + List AppBar'ında aktif filtre rozeti |
| Detail ekranı | Route argümanı **id**; ekran **kendi cubit'i** ile `GET /providers/{id}` çeker (kendi loading/error/notfound; 404→NotFound) |
| Navigation | Pure Flutter `Navigator` + `onGenerateRoute` (go_router yok). **Root = `RootShell`**: Material 3 `NavigationBar` 2 sekme (**Home** + **Settings**), sekme durumu `IndexedStack` ile korunur. Filter (E2) ve Detail (E3) **tam ekran push** (alt nav gizlenir). Filter `Navigator.pop(filter)` döndürür. Rotalar: `/`, `/filter`, `/detail/:id` |
| Settings/Profil | `features/settings` (sadece presentation): tema toggle (ThemeCubit), dil toggle (LocaleCubit), **mock senaryo seçici** (MockConfig), statik profil bilgisi (sahte ad/avatar). **BottomNav 2. sekmesi** olarak erişilir |
| DI | `RepositoryProvider` + `BlocProvider` (flutter_bloc ile gelir); `Dio`+`MockConfig` repository'ye inject |
| Hata yönetimi | Pure Dart `sealed Failure`; `RemoteDataSource` `DioException` fırlatır, **`RepositoryImpl` `try/catch` ile Failure'a map** (`_mapFailure`: 404→NotFound, 5xx→Server, connectionError→Network, timeout→Timeout), Cubit state'e koyar. `Either`/fpdart yok |
| Paket politikası | **Minimum paket, pure Dart önceliği.** Çekirdek runtime: `flutter_bloc` + `easy_localization` + `dio`; `bloc_test` sadece test. ❌ http_mock_adapter, ❌ dio_smart_retry (hand-roll) |
| Lokalizasyon (i18n) | **`easy_localization`** (tr + en). Çeviriler `assets/translations/{tr,en}.json`. UI'da ham key YOK → tüm key'ler **`AppStrings`** sabit sınıfında, `AppStrings.x.tr()`. Locale: `system + manuel toggle` (`LocaleCubit`, persist'i easy_localization yapar). Codegen yok. Bkz. `docs/research/localization.md` |
| Design system | **Material 3 + pure Dart `ThemeExtension` token'lar** (codegen yok). Seed **#0061A4** medikal mavi; `ColorScheme.fromSeed` light+dark. Token'lar: `AppSpacing`, `AppColors` (success/warning/brand + rating + kategori renkleri), `AppElevation` (shadow). Font **Inter** (asset, google_fonts yok). Tema: `ThemeMode.system` + **manuel toggle (`ThemeCubit`)**. A11y: 48dp tap target, Semantics, font scale. Bkz. `docs/research/design-system.md` |
| Sürüm | Flutter 3.44.0 / Dart 3.12.0 |

### Bilinçli olarak EKLENMEYENLER (pure Dart yazılır)
`freezed`, `json_serializable` / `build_runner`, `dartz` / `fpdart`, `get_it` / `injectable`,
`go_router`, `equatable` (state eşitliği elle). Gerekçe: 48h'de codegen riski + bağımlılık şişmesi.

## 3. Klasör yapısı

**Kanonik feature-first Clean Architecture:**
- **Her feature kendi `data/domain/presentation` katmanını barındırır** (self-contained).
- **Sadece gerçekten paylaşılan/tekrarlayan altyapı** `core/` altında: network client, error/failures,
  theme/design-system, localization, ortak reusable widget'lar.
- Aynı entity'yi (provider) paylaşan **List + Filter + Detail tek feature**: `features/providers`
  (list ve detail aynı `HealthcareProvider` + `ProvidersRepository`'yi kullandığı için bölmek
  yanlış olur). **Settings/Profile** ayrı feature (kendi domain/data'sı yok, sadece presentation).
- Feature'lar birbirini import etmez; ortak şeyleri `core`'dan alır.

```
lib/
├── main.dart                 # EasyLocalization.ensureInitialized + runApp
├── app/
│   ├── app.dart              # MaterialApp + theme/locale delegate + global DI
│   ├── root_shell.dart       # NavigationBar (Home|Settings) + IndexedStack
│   └── router.dart           # route adları + onGenerateRoute (/, /filter, /detail/:id)
│
├── core/                     # YALNIZCA paylaşılan/cross-cutting altyapı
│   ├── network/              # api_client (buildDio), mock_interceptor (fake backend),
│   │                         #   mock_config (MockScenario+MockConfig), retry_interceptor
│   ├── error/                # exceptions.dart, failures.dart (sealed) + mapDioException→Failure
│   ├── localization/         # app_strings (static const key'ler),
│   │                         #   locale_cubit (system/manual dil toggle)
│   ├── theme/                # design system (ThemeExtension, codegen yok):
│   │                         #   app_colors (success/warning/brand+rating+kategori), app_spacing,
│   │                         #   app_elevation, app_theme (ColorScheme.fromSeed(#0061A4)+Inter),
│   │                         #   theme_cubit (ThemeMode toggle), theme_x (context getter'ları)
│   └── widgets/              # DS (const StatelessWidget): app_button, app_card, app_chip,
│                             #   app_loading_view, app_empty_view, app_error_view (retry),
│                             #   rating_stars, section_header
│
└── features/
    ├── providers/            # List + Filter + Detail (aynı entity → TEK feature)
    │   ├── data/
    │   │   ├── dto/          # provider_dto (fromJson null-tolerant + toEntity),
    │   │   │                 #   paginated_response_dto
    │   │   ├── datasources/  # providers_remote_data_source (abstract + Impl, dio sarar)
    │   │   └── repositories/ # providers_repository_impl (DioException→Failure map)
    │   ├── domain/
    │   │   ├── entities/     # healthcare_provider, provider_category, provider_filter
    │   │   ├── repositories/ # providers_repository.dart (abstract, dio-free)
    │   │   └── usecases/     # get_providers (filter+page), get_provider_by_id
    │   └── presentation/
    │       ├── cubit/        # providers_list_cubit/state (load/search/filter/retry),
    │       │                 #   provider_detail_cubit/state (load/retry; Loading/Success/NotFound/Failure)
    │       ├── pages/        # providers_list_page (E1), provider_filter_page (E2),
    │       │                 #   provider_detail_page (E3)
    │       └── widgets/      # provider_card, filter alan seçicileri (country/city/category)
    │
    └── settings/             # Ayarlar/profil (kendi domain/data'sı yok — sadece presentation)
        └── presentation/
            ├── cubit/        # (opsiyonel) profile statik verisi
            ├── pages/        # settings_page (tema toggle, dil toggle, mock senaryo, statik profil)
            └── widgets/      # settings_tile, mock_scenario_selector

assets/
├── mock/providers.json       # ~25-40 sağlayıcı (ham liste); MockInterceptor okur,
│                             #   query'e göre filtreler+sayfalar. Bazı alanlar bilerek null/eksik
├── translations/{tr,en}.json # easy_localization çevirileri (UI metinleri)
└── fonts/Inter-*.ttf         # Inter (Regular/Medium/SemiBold/Bold) + OFL.txt
```

> **Taşıma notu:** Mevcut `lib/features/providers/domain/*` zaten doğru yerde (taşıma yok).
> Eklenecekler: `features/providers/{data,presentation}`, `features/settings/presentation`,
> ve paylaşılan altyapı `core/{network,error,theme,localization,widgets}`.

> Veri akışı: UI → Cubit → UseCase → Repository → RemoteDataSource(dio.get) →
> **MockInterceptor** (asset oku, filtre+pagination, latency/status) → Response → DTO → Entity.
> `providers.json` ham array; interceptor `{items, page, total, hasMore}` paginated response üretir.

> Not: Kategori/ülke/şehir gibi **domain enum/değerleri** çeviri key'lerine map'lenir
> (ör. `ProviderCategory.cardiology` → `category.cardiology`); mock JSON ham domain değerini
> tutar, UI'da `.tr()` ile gösterilir. Sağlayıcı adı/şehir gibi serbest veriler çevrilmez.

## 4. Akış & state yönetimi

**Veri akışı (her sorgu):**
`UI → Cubit → UseCase → Repository → RemoteDataSource(dio.get) → MockInterceptor (fake backend:
asset oku, filtre+sayfala, latency/status/error) → Response → DTO → Entity → Cubit state → UI`.
Domain `dio` görmez; bağımlılıklar içeri akar.

**Tek aktif filtre objesi** (`ProviderFilter { query, country, city, category, page }`) her şeyi taşır;
**search + filtre birleşik (AND)**.

**ProvidersListCubit** (List + arama + filtre + infinite scroll):
- `load()` — page=1, tam ekran Loading → Success/Empty/Failure.
- `search(query)` — **debounce ~400ms** (pure Dart `Timer`), filtre.query güncelle, page=1, yeniden yükle.
- `applyFilter(filter)` — **Filter sayfasından** `Navigator.pop(filter)` ile dönen filtreyi al,
  query ile birleştir (AND), page=1, yeniden yükle. (Filter sayfası kendi lokal state'iyle seçim
  yapar; "Uygula"da sonucu döndürür — cubit paylaşımı yok.)
- `clearFilters()` — filtreyi sıfırla (Filter sayfasındaki "Temizle" veya AppBar), yeniden yükle.
- `loadMore()` — liste sonunda, page+1, **mevcut listeye ekle** (tam ekran loading değil).
- `retry()` — son başarısız çağrıyı tekrarla.

**İki tür loading (infinite scroll inceliği):**
| Durum | UI |
|---|---|
| İlk yükleme / yeni arama-filtre | **shimmer skeleton** (ProviderCardSkeleton listesi) |
| `loadMore` (sayfa ekleme) | listenin altında küçük spinner (liste görünür kalır) |
| `loadMore` hatası | liste altında "tekrar dene" satırı |

Empty/Error gösterimi tipli: liste boşsa `AppEmptyView(EmptyType.noResults)`; hata varsa
`AppErrorView(failure.toErrorType(), onRetry)`. (Bkz. §5 UI state türleri.)

**State (sealed, Dart 3):** `ProvidersInitial` / `ProvidersLoading` /
`ProvidersSuccess(items, filter, hasMore, isLoadingMore)` (boşsa `isEmpty` → empty UI) /
`ProvidersFailure(failure, filter)`. UI'da exhaustive `switch`.

**ProviderDetailCubit:** `load(id)`, `retry()` → `DetailLoading` / `DetailSuccess(provider)` /
`DetailNotFound` (404) / `DetailFailure(failure)`.

**Hata yolu (3 katman, tek sorumluluk):**
1. Kaynak (MockInterceptor/dio) → `DioException` (connectionError / timeout / badResponse 404|5xx).
2. Repository → `try/catch` ile **domain Failure**'a map (NetworkFailure / TimeoutFailure /
   NotFoundFailure / ServerFailure / UnknownFailure). Domain dio-free kalır.
3. Cubit → Failure'ı error state'e koyar; UI error view + **Retry** gösterir.
   `RetryInterceptor` ağ/timeout'ta **1 kez otomatik** retry (flaky senaryosu için).

## 5. Navigation iskeleti & tasarım yol haritası

### Navigation (BottomNav shell + tam ekran push)
Root = **`RootShell`**: `Scaffold` + `NavigationBar` (Material 3) 2 sekme:
**Home** (providers list) · **Settings**. Sekme durumu korunur (`IndexedStack`).
Filter ve Detail **alt nav'ın dışında, tam ekran push** edilir (alt nav gizlenir, geri ile dönülür).

```
RootShell (NavigationBar: Home | Settings)
 ├── tab 0: ProvidersListPage ──push──> ProviderFilterPage  (tam ekran, pop(filter))
 │                             └─push──> ProviderDetailPage  (tam ekran)
 └── tab 1: SettingsPage
```
Rotalar (`onGenerateRoute`): `/` (RootShell), `/filter`, `/detail/:id`. Sekmeler shell içinde.

### Ekran layout'ları

**E1 — ProvidersListPage (Home tab)**
```
AppBar:  [MediFinder]                    (başlık)
SearchField (debounce 400ms) ........... [Filter ⌕•rozet]
─ state switch ─
 Loading  → skeleton/shimmer kartlar (AppLoadingView)
 Failure  → AppErrorView (mesaj + Retry)
 Empty    → AppEmptyView (ikon + "sonuç yok")
 Success  → ListView.builder( ProviderCard )  + alt: loadMore spinner / retry satırı
```
**ProviderCard:** avatar/ikon · ad (titleMedium) · kategori chip · şehir+ülke (bodySmall) · RatingStars (null→gizle). Tap → Detail.

**E2 — ProviderFilterPage (tam ekran push)**
```
AppBar:  [← Filtrele]                    [Temizle]
 Ülke      → seçici (dropdown/picker)
 Şehir     → seçici (ülkeye bağlı)
 Kategori  → seçici / chip grubu
 ───
 [ Uygula ]  (AppButton, primary)  → Navigator.pop(filter)
```
Kendi lokal state'i; cubit paylaşmaz. Aktif seçim sayısı List AppBar'ında rozet olur.

**E3 — ProviderDetailPage (tam ekran push, id ile)**
```
AppBar:  [← ProviderName]
 ─ DetailCubit state switch ─
 Loading → AppLoadingView
 NotFound→ AppEmptyView ("bulunamadı")
 Failure → AppErrorView (Retry)
 Success →
   Header:  avatar · ad · kategori chip · RatingStars · şehir/ülke
   Section "İletişim":  telefon / email / website / adres  (null olanlar gizlenir)
   Section "Hakkında":  bio (yoksa gizle)
```

**Settings (Settings tab)**
```
AppBar:  [Ayarlar]
 Profil kartı: statik avatar + ad (sahte)
 Tema:  ThemeMode seç (system/light/dark)
 Dil:   tr / en  (LocaleCubit)
 ─ Geliştirici ─
 Mock senaryo: Dropdown<MockScenario> (success/empty/slow/networkError/serverError/timeout/flaky)
```

### Ortak (reusable) component'ler → `core/widgets/`
Tüm DS component'leri `const StatelessWidget`, token'larla (`context.spacing/appColors/colors/text`):
- **AppScaffold** (opsiyonel) — ortak padding/AppBar düzeni
- **AppButton** — primary/secondary, `isLoading`
- **AppCard** — kart kabuğu (radius, elevation token, onTap)
- **AppChip** — kategori/filtre etiketi
- **AppEmptyView** — **`EmptyType`** alır (aşağıda); ikon + başlık + mesaj
- **AppErrorView** — **`ErrorType`** + `onRetry` alır (aşağıda); ikon + mesaj + **Retry**
- **RatingStars** — rating göstergesi (null güvenli)
- **SectionHeader** — detayda bölüm başlığı
- **Shimmer / Skeleton** — pure Dart loading skeleton (aşağıda)

> Feature'a özgü (paylaşılmayan) widget'lar feature'ın `presentation/widgets/`'inde:
> `ProviderCard`, filter alan seçicileri, `MockScenarioSelector`, ve feature'a özgü skeleton
> düzenleri (`ProviderCardSkeleton`, `ProviderDetailSkeleton`).

### UI state türleri (tipli, Home + Detail ortak) → `core/widgets/`

**`EmptyType` enum** — her tür kendi ikon + başlık/mesaj key'ini taşır:
`noResults` (arama/filtre sonuç yok), `noData` (hiç veri yok). `AppEmptyView(EmptyType)` bunu render eder.

**`ErrorType` enum** — UI tarafının hata türü: `network` (offline), `server`, `timeout`,
`notFound`, `unknown`. Her tür ikon + mesaj key + (retry gösterilsin mi) taşır.
`AppErrorView(ErrorType, onRetry)` **tek widget yapısı** tüm hata türlerini karşılar.

**Failure → ErrorType köprüsü:** Domain `sealed Failure` (Network/Server/Timeout/NotFound/Unknown)
UI'da bir extension/helper ile `ErrorType`'a map'lenir (`failure.toErrorType()`). Domain UI'yi
bilmez; eşleme presentation katmanında. Home ve Detail aynı `EmptyType`/`ErrorType` + view'leri kullanır.

### Loading skeleton (shimmer) — pure Dart (paket yok)
Resmî Flutter cookbook tekniği: `ShaderMask(blendMode: srcATop)` + `AnimationController` +
kayan `LinearGradient` (`GradientTransform`). `core/widgets/`'te reusable **`Skeleton`** kutusu
(width/height/radius) + **`Shimmer`** sarmalayıcı. Gerçek layout'u taklit eden skeleton'lar:
`ProviderCardSkeleton` (liste — avatar + 2-3 çubuk), `ProviderDetailSkeleton` (detay — başlık +
bloklar). `AppLoadingView` liste/detay bağlamına göre uygun skeleton'u gösterir.
**Not (güncel API):** `Color.withOpacity` deprecated → **`withValues(alpha:)`** kullanılacak;
`AnimationController` `dispose` edilecek.

## 6. Null / eksik veri stratejisi

- Zorunlu alanlar (id, name, category, country, city): DTO `fromJson`'da güvenli parse, kategori
  bilinmiyorsa `generalPractice` fallback.
- Opsiyonel alanlar (rating, bio, phone, email, website, address, photoUrl): nullable; UI'da
  yoksa gizle veya "—" göster. Mock JSON'da bazı kayıtlarda bilinçli eksik.

## 6. Test planı (bonus)

- `providers_cubit_test.dart` — load/hata/filtre/retry (bloc_test). Senaryolar `MockConfig` ile sürülür.
- `provider_detail_cubit_test.dart` — success / notfound(404) / failure.
- `provider_filter_test.dart` — `matches` kombinasyonları.
- `provider_dto_test.dart` — `fromJson` null/eksik toleransı, `toEntity`; `PaginatedResponseDto.fromJson`.
- `mock_interceptor_test.dart` — her `MockScenario` → doğru Response/DioException (empty/server/timeout/flaky).
- 1 widget test — kart null rating, empty view.

## 7. Doğrulama

1. `flutter analyze` → 0 issue.
2. `flutter test` → tümü geçer.
3. `flutter run` → loading görünür (latency), search çalışır, **Filter sayfası**na git→seç→Uygula→
   sonuç (boş→empty), karta tıkla→detail (404→notfound), **debug menüden senaryo değiştir**
   (slow/error/offline/flaky) → error+retry akışları görünür.
4. README: mimari, state yönetimi, mock API/senaryolar, klasör yapısı, çalıştırma, trade-off'lar.

## 8. Uygulama sırası

1. Domain ✅ (entity, category, filter, repo interface, use-case'ler) — `getProviders` pagination
   parametresi için ufak revizyon gerekebilir
2. Core — **2a. Localization** (easy_localization+flutter_localizations pubspec;
   `assets/translations/{tr,en}.json`; `AppStrings`; `LocaleCubit`) →
   **2b. Design system** (Inter .ttf ✅ → pubspec fonts; token extension'ları, app_theme,
   theme_cubit, theme_x, DS component'leri) → **2c. error (Failure tipleri) + state widget'ları**
3. Data — **3a. API/mock** (pubspec `dio`; `api_client`, `mock_config`, `mock_interceptor`,
   `retry_interceptor`; `assets/mock/providers.json` ~25-40 kayıt) → **3b. DTO** (provider_dto,
   paginated_response_dto) → **3c. RemoteDataSource** (dio sarar) → **3d. RepositoryImpl**
   (DioException→Failure) → **3e. debug menü** (MockScenario dropdown)
4. Presentation —
   **4a. features/providers** (providers_list_cubit/state + provider_detail_cubit/state;
   list page + **filter page** + detail page; provider_card, filter field'leri, rating_stars) →
   **4b. features/settings** (settings_page: tema/dil toggle + mock senaryo seçici + statik profil).
   Tüm metinler `AppStrings.x.tr()`
5. App wiring (main.dart: `EasyLocalization.ensureInitialized` + widget; app.dart: theme/locale
   delegate'leri + global DI; **root_shell.dart: NavigationBar Home|Settings + IndexedStack**;
   router.dart: onGenerateRoute [/, /filter, /detail/:id])
6. analyze + fix
7. Testler (bonus)
8. README

> Çekirdek paket kararı: `flutter_bloc` + `easy_localization` + `flutter_localizations` + `dio`.
> Inter fontları `assets/fonts/` altına eklendi (OFL).

## 9. İlerleme durumu

- [x] Plan & kararlar sabitlendi
- [x] Proje oluşturuldu, pubspec sadeleştirildi, klasör iskeleti, `flutter pub get`
- [x] Domain katmanı (entity / category / filter / repo interface / use-case'ler)
- [ ] Core katmanı
- [ ] Data katmanı
- [ ] Presentation katmanı
- [ ] App wiring & navigation
- [ ] analyze + run doğrulama
- [ ] Testler
- [ ] README
