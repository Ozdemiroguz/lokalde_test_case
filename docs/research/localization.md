# Flutter Localization (easy_localization) — Best Practices (2024-2025)

> Araştırma notu — MediFinder case study için. Tarih: 2026-06-01.
> **Kararlar:** `easy_localization ^3.0.8`; diller **tr + en**; çeviriler JSON asset'lerde
> (`assets/translations/{tr,en}.json`); UI'da ham key YOK → tüm key'ler **`AppStrings`** sabit
> sınıfında; locale **system + manuel toggle** (`LocaleCubit`); **codegen YOK**.
> `easy_localization` paket-minimalizmi kuralına bir istisnadır — bkz. [dependency-policy.md](dependency-policy.md).

## Özet / yaklaşım (TL;DR)

`easy_localization ^3.0.8` (pub.dev güncel, 24 Tem 2025). Çeviriler `assets/translations/en.json`
ve `tr.json`. `main()` içinde `EasyLocalization.ensureInitialized()`, `EasyLocalization` widget'ı
`MaterialApp`'i sarar.

**Kritik nokta:** easy_localization locale'i zaten kendi tutar ve `saveLocale: true` (varsayılan) ile
cihazda kalıcı saklar. Bu yüzden ayrı `LocaleCubit` **state açısından gereksizdir (redundant)**. Ancak
"ThemeMode-stili system + manuel" gereksinimi ve flutter_bloc tutarlılığı için **ince bir `LocaleCubit`
köprüsü** mantıklı: source of truth easy_localization'da kalır, Cubit yalnızca `setLocale`/`resetLocale`
çağırır ve "system mı manuel mi" tercihini taşır. UI'da hiç çıplak key olmaması için tüm key'ler
**`AppStrings` `static const`** sınıfında toplanır, `AppStrings.x.tr()` ile kullanılır (codegen yok).

## Kurulum

**pubspec.yaml:**
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  easy_localization: ^3.0.8

flutter:
  assets:
    - assets/translations/
```
Dosya adları `{languageCode}.json` (örn. `tr.json`); `assets:` altında klasör bildirilmeli.

**main.dart:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('tr'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      useOnlyLangCode: true,          // dosyalar tr.json / en.json
      useFallbackTranslations: true,  // eksik key fallback dosyasından
      // saveLocale: true,            // VARSAYILAN: seçilen locale kalıcı
      child: const MediFinderApp(),
    ),
  );
}

// MaterialApp:
MaterialApp(
  localizationsDelegates: context.localizationDelegates,
  supportedLocales: context.supportedLocales,
  locale: context.locale,
  // ...
);
```

Önemli parametreler:
- `supportedLocales` (zorunlu) — tr + en.
- `path` (zorunlu) — JSON klasörü.
- `fallbackLocale` — bulunamayan locale/key için; `en`.
- `useOnlyLangCode: true` — ülke kodsuz dosyalar için gerekli (varsayılan false).
- `useFallbackTranslations: true` — eksik key'i fallback dosyasından okur (sigorta).
- `saveLocale` — **varsayılan true**: seçilen locale SharedPreferences'a yazılır, sonraki açılışta yüklenir.
- `startLocale` — cihaz locale'ini override eder; **kullanmıyoruz** (sistemi takip etmek istiyoruz).

## Çeviri dosyaları (JSON, nesting, plural, args)

`en.json`:
```json
{
  "providers": { "title": "Providers",
    "count": { "one": "{} provider found", "other": "{} providers found" } },
  "filter": { "title": "Filter", "greeting": "Hello {name}" },
  "detail": { "title": "Provider Detail" }
}
```
`tr.json`:
```json
{
  "providers": { "title": "Sağlayıcılar",
    "count": { "one": "{} sağlayıcı bulundu", "other": "{} sağlayıcı bulundu" } },
  "filter": { "title": "Filtrele", "greeting": "Merhaba {name}" },
  "detail": { "title": "Sağlayıcı Detayı" }
}
```
Kullanım: dot notation `'providers.title'.tr()`; positional `tr(args: [...])`; named `tr(namedArgs: {'name': x})`;
plural `'providers.count'.plural(count)`.

## AppStrings merkezî key deseni

```dart
// lib/core/localization/app_strings.dart
abstract final class AppStrings {
  AppStrings._();
  // providers
  static const providersTitle = 'providers.title';
  static const providersCount = 'providers.count';
  // filter
  static const filterTitle    = 'filter.title';
  static const filterGreeting = 'filter.greeting';
  // detail
  static const detailTitle    = 'detail.title';
}
```
UI (key hiçbir zaman çıplak yazılmaz):
```dart
AppBar(title: Text(AppStrings.providersTitle.tr()));
Text(AppStrings.providersCount.plural(count));
Text(AppStrings.filterGreeting.tr(namedArgs: {'name': name}));
```

**AppStrings (manuel) vs codegen LocaleKeys:** İkisi de magic string'i kaldırır ve autocomplete verir.
Codegen JSON ile otomatik senkron kalır ama `build_runner` ister. AppStrings'i JSON'la elle senkron
tutmak 3 ekranlık app'te trivial → **AppStrings tercih edilir** (no-codegen kuralı). Codegen'in
ürettiği de zaten string sabitidir; AppStrings bunun manuel, build_runner'sız muadili.

## Runtime locale & LocaleCubit

easy_localization API: `context.setLocale(Locale('tr'))`, `context.locale`, `context.deviceLocale`,
`context.resetLocale()` (= sistemi takip et), `context.deleteSaveLocale()`.

**En temiz minimal yaklaşım — ince LocaleCubit köprüsü** (persistence'ı easy_localization yapar):
```dart
enum LocaleMode { system, manual }

class LocaleState {
  const LocaleState(this.mode);
  final LocaleMode mode;
}

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState(LocaleMode.system));

  Future<void> useSystem(BuildContext context) async {
    await context.resetLocale();
    await context.deleteSaveLocale();
    emit(const LocaleState(LocaleMode.system));
  }

  Future<void> setLocale(BuildContext context, Locale locale) async {
    await context.setLocale(locale);   // saveLocale:true -> kalıcı
    emit(const LocaleState(LocaleMode.manual));
  }
}
```
"system vs manual" ayrımına gerek yoksa Cubit'i atlayıp doğrudan `context.setLocale()` da geçerli (en yalın).

## Klasör yapısı

```
lib/core/localization/
  app_strings.dart     # AppStrings static const key'ler
  locale_cubit.dart    # ince LocaleCubit (system/manual)
assets/translations/
  tr.json
  en.json
```
AppStrings + LocaleCubit cross-cutting → `core/localization/`. JSON'lar `assets/translations/` altında, pubspec'te bundle.

## Tuzaklar & test

- **Asset bundle edilmemesi:** En sık hata; `assets: - assets/translations/` yoksa key'ler ham görünür. Yol değişince `flutter clean` + `pub get`.
- **`ensureInitialized()` unutulması:** `runApp` öncesi çağrılmazsa init hatası.
- **`useOnlyLangCode` uyumsuzluğu:** `tr.json` ama `Locale('tr','TR')` → eşleşmez. `Locale('tr')` + `useOnlyLangCode: true` tutarlı tut.
- **Eksik key:** Konsol `[WARNING] Localization key [x] not found` + key ekrana basılır. `useFallbackTranslations: true` ile fallback'ten oku.
- **`tr()` widget tree dışında:** init tamamlanmış olmalı; test/early-startup'ta dikkat.
- **Hot reload:** JSON değişikliği bazen hot restart gerektirir.
- **Test:** Localized widget testinde widget'ı `EasyLocalization` ile sar, setup'ta `await EasyLocalization.ensureInitialized()`, `pumpAndSettle()` ile çevirilerin yüklenmesini bekle; tr/en ayrı doğrula.

## easy_localization vs resmi gen-l10n (tradeoff)

gen-l10n (ARB + `flutter gen-l10n`) compile-time tip güvenliği, autocomplete ve tipli placeholder verir;
key typo'su build hatası olur. easy_localization codegen'siz, runtime'da JSON okur: kolay nesting, runtime
locale değiştirme, hızlı kurulum; ama compile-time tip güvenliği yok (eksik key runtime warning). 48h /
3 ekran / mock app için easy_localization'ın hız/sadelik avantajı tercih edildi; feda edilen compile-time
key doğrulaması kısmen **AppStrings** sabitleriyle telafi edilir.

## Bu app için öneri (minimal plan)

1. `easy_localization: ^3.0.8` + `flutter_localizations`; `assets/translations/` bildir.
2. `tr.json` + `en.json` (nested: `providers.*`, `filter.*`, `detail.*`, ortak `common.*`).
3. `main()`: `ensureInitialized()` → `EasyLocalization(...)` (tr,en / path / fallback en / useOnlyLangCode / useFallbackTranslations). `saveLocale` varsayılan true.
4. `MaterialApp`'e `context.localizationDelegates/supportedLocales/locale` bağla.
5. `core/localization/app_strings.dart`: tüm key'ler `static const`; UI'da yalnızca `AppStrings.x.tr()`.
6. `core/localization/locale_cubit.dart`: ince `LocaleCubit` (system=`resetLocale`+`deleteSaveLocale`, manual=`setLocale`).
7. Codegen YOK.

## Kaynaklar

- https://pub.dev/packages/easy_localization — Resmi readme. Sürüm 3.0.8, kurulum, `EasyLocalization` parametreleri, `.tr()`/`plural()`/args/namedArgs, `setLocale`/`locale`/`resetLocale`/`deviceLocale`/`deleteSaveLocale`, JSON nesting, codegen (`generate -f keys`).
- https://github.com/aissat/easy_localization — Resmi repo. Parametre varsayılanları: `saveLocale` default **true**, `useOnlyLangCode`/`useFallbackTranslations` default false, `startLocale`. v3.0.8 (24 Tem 2025).
- https://github.com/aissat/easy_localization/issues/430 — `startLocale` vs `saveLocale` öncelik (saved öncelikli) tuzağı.
- https://github.com/aissat/easy_localization/issues/394 — eksik key uyarısı davranışı.
- https://blog.logrocket.com/internationalizing-app-flutter-easy-localization/ — easy_localization rehberi (^3.0.0, 2022); assets, iOS Info.plist, codegen notu. (API'ler pub.dev'den doğrulandı.)
- https://docs.flutter.dev/ui/internationalization — Resmi Flutter i18n (gen-l10n karşılaştırma noktası).
- https://flutterlocalisation.com/blog/flutter-easy-localization-vs-official — 2025 karşılaştırma: gen-l10n tip güvenliği vs easy_localization esnekliği; küçük app'te easy_localization önerisi.
- https://lokalise.com/blog/translation-keys-naming-and-organizing/ + https://simplelocalize.io/blog/posts/best-practices-for-translation-keys/ — key adlandırma/hiyerarşi best practice (AppStrings yapısını destekler).

> **Doğrulama notu:** `EasyLocalization` widget parametreleri, `.tr()`/`context.setLocale`/`saveLocale`
> varsayılanı doğrudan resmî pub.dev readme + GitHub repo (v3.0.8) ile doğrulandı.
