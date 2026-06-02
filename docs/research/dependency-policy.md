# Bağımlılık Politikası (Dependency Policy)

> **PROJE KURALI (2026-06-01):** Mümkün olduğunca **az paket**. Gereksiz hiçbir paket eklenmez.
> **Pure Dart / Flutter SDK önceliklidir.** Bir işi SDK ile yapabiliyorsak paket eklemeyiz;
> gerekirse ilgili kodu (model, mapper, result tipi, validasyon, vb.) **kendimiz yazarız**.
> Yeni bir paket eklemeden önce: "Bunu pure Dart ile yazabilir miyim?" → cevap evet ise paket eklenmez.

Bu kural, [clean-architecture-bloc.md](clean-architecture-bloc.md) ve
[state-management.md](state-management.md) dosyalarındaki "overkill" değerlendirmelerinin
üstündedir ve onları sıkılaştırır.

## Karar tablosu

| İhtiyaç | Paket? | Karar |
|---|---|---|
| State management (seçildi) | `flutter_bloc` | ✅ Eklenir — çekirdek mimari kararı, pure Dart karşılığı boilerplate'i değmez. |
| Lokalizasyon (seçildi) | `easy_localization` + `flutter_localizations` | ✅ Eklenir (bilinçli istisna) — tr+en i18n. Pure Dart Map lookup mümkün ama locale persist, fallback, plural, asset yükleme tekerleğini yeniden icat etmemek için. UI'da ham key yok → `AppStrings` sabitleri. Codegen kullanılmaz. Bkz. `docs/research/localization.md`. |
| Networking (seçildi) | `dio` | ✅ Eklenir (bilinçli istisna) — "gerçek API servisi" hissi için gerçek client. Arkasında gerçek backend yerine kendi `MockInterceptor` asset JSON'dan cevap döner (latency/status/pagination/senaryolar). Bkz. `docs/research/networking-mock-api.md`. |
| Image cache (seçildi) | `cached_network_image` | ✅ Eklenir (bilinçli istisna) — provider avatar'ları için disk+memory cache + placeholder/error builder. `AppAvatar` bunu sarar (loading→shimmer, error/null→placeholder ikon). Pure `Image.network` disk cache yapmaz; tekerleği yeniden icat etmemek için. |
| HTTP cache (seçildi) | `dio_cache_interceptor` | ✅ Eklenir (bilinçli istisna) — dio katmanında HTTP cache (offline'da/`5xx`'te cache'ten dönme). Cache, repository/DTO değil dio sahiplenir → katmanlar temiz. `NetworkCacheOptions` tek yerden config; mock senaryo değişiminde `store.clean()` ile cache temizlenir (yoksa eski success hata senaryolarını maskeler — test ile doğrulandı). |
| Tema persist (seçildi) | `shared_preferences` | ✅ Eklenir (bilinçli istisna) — seçilen `ThemeMode`'u açılışlar arası saklamak için. (Dil tercihi zaten `easy_localization` tarafından persist ediliyor.) Pure Dart dosya I/O + path_provider yine paket gerektirirdi; standart/Flutter-Favorite çözüm tercih edildi. |
| Dış bağlantı (seçildi) | `url_launcher` | ✅ Eklenir (bilinçli istisna) — detay iletişim satırları için tel/mailto/https/maps açma (gerçek davranış). SDK'da yerel karşılığı yok. iOS native plugin → `pod install` gerekir. |
| Networking mock (test) | `http_mock_adapter` | ❌ Eklenmez — kendi `MockInterceptor`'ımız hem runtime fake backend hem testi karşılar. |
| Retry | `dio_smart_retry` | ❌ Eklenmez — ~30 satır hand-rolled `onError` retry interceptor yeterli; backoff/status listesi overkill. |
| Value equality (state/entity) | `equatable` | ⚠️ Opsiyonel — Dart 3 ile `==`/`hashCode` veya records elle yazılabilir. Tercihen **pure Dart**; sadece state sınıfı sayısı artarsa `equatable` düşünülür. |
| Result / hata yönetimi | `dartz`, `fpdart` | ❌ Eklenmez — pure Dart `sealed class Result` / `sealed class Failure` + `try/catch` yazılır. |
| Dependency injection | `get_it`, `injectable` | ❌ Eklenmez — `RepositoryProvider`/`BlocProvider` (flutter_bloc ile zaten gelir) kullanılır. |
| Immutability / copyWith / unions | `freezed` | ❌ Eklenmez — `copyWith` ve sealed sınıflar elle yazılır (codegen kurulumu 48h'de risk). |
| JSON | `json_serializable`, `build_runner` | ❌ Eklenmez — mock data için elle `fromJson`/`toEntity` yazılır. |
| Navigation | `go_router` | ⚠️ Değerlendirilecek — 3 ekran için Flutter SDK `Navigator` (named routes / `Navigator.push`) yeterli olabilir. Önce pure Navigator; gerçekten gerekçe çıkarsa `go_router`. |
| Routing/state-mgmt dışı UI (shimmer, vb.) | çeşitli | ❌ Eklenmez — loading/empty/error görünümleri SDK widget'larıyla (`CircularProgressIndicator`, custom skeleton) yazılır. |
| Test | `flutter_test`, `bloc_test`, `mocktail` | ⚠️ `flutter_test` SDK'da. `bloc_test`/`mocktail` yalnızca **bonus test** yazılacaksa eklenir; mock'lar elle de yazılabilir. |

## İlkeler
1. **SDK önce.** `dart:core`, `flutter/material`, `flutter_bloc` ile çözülebilen şey için paket eklenmez.
2. **Codegen yok** (freezed/json_serializable/injectable/build_runner) — elle yazılır.
3. **Çekirdek bağımlılıklar:** `flutter_bloc` (state) + `easy_localization` (i18n) + `dio` (+`dio_cache_interceptor`, networking) + destek paketleri (`cached_network_image`, `shared_preferences`, `url_launcher`). Her biri yukarıda gerekçeli. Yeni ekleme açık gerekçe ister; codegen/DI/Result paketleri hâlâ ❌.
4. Her yeni pakette README'de "neden eklendi" tek satırla belgelenir.
5. `pubspec.yaml` minimum tutulur; kullanılmayan bağımlılık bırakılmaz.

## Güncel pubspec (gerçek)
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_bloc: ^9.1.1          # state — Cubit + sealed state
  easy_localization: ^3.0.8     # i18n (tr/en), UI'da .tr() AppStrings'te gizli
  dio: ^5.9.2                   # gerçek HTTP client (arkada mock interceptor)
  dio_cache_interceptor: ^4.0.6 # dio katmanında HTTP cache
  cached_network_image: ^3.4.1  # avatar disk/memory cache + placeholder
  shared_preferences: ^2.5.5    # ThemeMode persist
  url_launcher: ^6.3.2          # tel/mailto/https/maps

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  bloc_test: ^10.0.0            # cubit testleri

flutter:
  uses-material-design: true
  assets:
    - assets/mock/
    - assets/translations/
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
```
