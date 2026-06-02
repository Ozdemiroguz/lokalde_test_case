# Flutter Design System — Best Practices (2024-2025)

> Araştırma notu — MediFinder case study için. Tarih: 2026-06-01.
> **Karar:** Design token'lar **pure Dart + `ThemeExtension`** ile, codegen/ekstra paket yok.
> [dependency-policy.md](dependency-policy.md) ile uyumlu. Kaynaklar dosya sonunda.
>
> ## Sabitlenen tasarım kararları (2026-06-01)
> - **Seed renk:** `#0061A4` (medikal mavi). `ColorScheme.fromSeed` light + dark bundan üretir.
> - **Tema modu:** `ThemeMode.system` + **manuel toggle** (`ThemeCubit`, AppBar'da güneş/ay ikonu).
> - **Font:** **Inter** (asset olarak gömülür; `google_fonts` paketi YOK, `.ttf` elle eklenir,
>   SIL OFL lisansı). `TextTheme`'e `fontFamily: 'Inter'` ile uygulanır.
> - **Token kapsamı:** `AppSpacing` (xs/sm/md/lg/xl + radius), `AppColors` (success/warning/brand
>   **+ rating + kategori renkleri**), `AppElevation/Shadow` (kart gölge token'ı).
> - **A11y temelleri:** min 48dp tap target, `Semantics` etiketleri, dinamik font scale uyumu.
> - **Kategori renk token'ı:** her `ProviderCategory` için bir renk (chip/kart görsel ayrımı).
> - Atlanan: duration token, breakpoint/screenutil, theme_tailor/codegen, özel ikon seti.

## Özet / yaklaşım (TL;DR)

3 ekranlık, mock data, Clean Architecture + `flutter_bloc`, 48 saatlik bu uygulama için doğru
yaklaşım sade ve idiomatik: **Material 3'ü temel al**, `ColorScheme.fromSeed` ile light/dark renk
şemalarını üret, **kendi semantic token'larını (renk dışı: spacing/radius + Material'da olmayan
brand/success/warning renkleri) pure-Dart `ThemeExtension<T>` sınıfları olarak tanımla** ve bunları
`ThemeData.extensions` ile bağla. Token'lara `Theme.of(context).extension<AppSpacing>()` ile eriş;
light↔dark geçişlerinde `lerp` otomatik animasyon sağlar.

- **Codegen YOK.** `theme_tailor` güçlü ama `build_runner` + annotation ister → kuralımıza aykırı,
  overkill. 2-3 küçük extension için boilerplate'i elle yazmak kabul edilebilir.
- **Ekstra paket YOK.** `flutter_screenutil`, `forui`, `flutter_shadcn_ui` bu ölçek için gereksiz.
  Material 3 + `MediaQuery`/`LayoutBuilder` yeter.
- **Renk:** Material rolleri (`primary`, `surface`, `onSurface`...) için `ColorScheme`; Material'da
  karşılığı olmayanlar (brand, success, warning, info) için kendi `ThemeExtension` token'ların.
- **Component:** `core/theme` (token + tema) + `core/widgets` (atomik `AppButton`, `AppCard`,
  `AppChip`). Composition over inheritance, `const` constructor, küçük odaklı widget.
- **Atla:** Widgetbook, golden test, atomic design tam katmanlaması, responsive sizing paketleri, codegen.

---

## Design token nedir & pure Dart + ThemeExtension ile tanımlama

**Design token** = bir tasarım kararının adlandırılmış, yeniden kullanılabilir en küçük birimi
(renk, spacing, radius, typography, elevation, duration). Sihirli sabitler (`EdgeInsets.all(16)`)
yerine isimlendirilmiş tek-kaynak (`AppSpacing.md`). İdeal token'lar **küçük, immutable, composable**;
aynı domain'e ait token'lar tek extension'da gruplanır.

Flutter'ın resmi `ThemeExtension<T extends ThemeExtension<T>>` sınıfı iki metot zorunlu kılar
(https://api.flutter.dev/flutter/material/ThemeExtension-class.html):
- **`copyWith()`** — verilen alanları değiştiren kopya.
- **`lerp(other, t)`** — iki tema arasında interpolation; light↔dark geçişte Flutter **otomatik animasyonlar**.

```dart
// core/theme/app_spacing.dart
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';

@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4, this.sm = 8, this.md = 16, this.lg = 24, this.xl = 32, this.radius = 12,
  });

  final double xs, sm, md, lg, xl, radius;

  @override
  AppSpacing copyWith({double? xs, double? sm, double? md, double? lg, double? xl, double? radius}) =>
      AppSpacing(
        xs: xs ?? this.xs, sm: sm ?? this.sm, md: md ?? this.md,
        lg: lg ?? this.lg, xl: xl ?? this.xl, radius: radius ?? this.radius,
      );

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t)!, sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!, lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!, radius: lerpDouble(radius, other.radius, t)!,
    );
  }
}
```

```dart
// core/theme/app_colors.dart — Material'da OLMAYAN semantic renkler
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.success, required this.warning, required this.brand});
  final Color success, warning, brand;

  @override
  AppColors copyWith({Color? success, Color? warning, Color? brand}) => AppColors(
        success: success ?? this.success, warning: warning ?? this.warning, brand: brand ?? this.brand);

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
    );
  }

  static const light = AppColors(success: Color(0xFF2E7D32), warning: Color(0xFFED6C02), brand: Color(0xFF0061A4));
  static const dark  = AppColors(success: Color(0xFF66BB6A), warning: Color(0xFFFFB74D), brand: Color(0xFF9ECAFF));
}
```

**ThemeData'ya bağlama + erişim:**
```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0061A4)),
  extensions: const [AppSpacing(), AppColors.light],
);

final spacing = Theme.of(context).extension<AppSpacing>()!;
Padding(padding: EdgeInsets.all(spacing.md), child: ...);
```

VGV önerisi: null-check'i tek yerde toplayan **helper getter extension** (VGV, 30 Eyl 2025):
```dart
// core/theme/theme_x.dart
extension AppThemeX on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppColors  get appColors => Theme.of(this).extension<AppColors>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme  get text => Theme.of(this).textTheme;
}
// kullanım: context.spacing.md, context.appColors.success
```

---

## Renk sistemi & light/dark tema

Resmi öneri: renkleri **`ColorScheme.fromSeed()`** ile tek seed'den üret — tüm renkleri light/dark
için ayarlar, kontrast/erişilebilirlik kılavuzlarına uyar. Override'lardan kaçın, `fromSeed`'e güven.

```dart
final lightScheme = ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light);
final darkScheme  = ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark);
```

**Role colors vs semantic tokens:**

| Durum | Kullan |
|---|---|
| `primary`, `secondary`, `surface`, `onSurface`, `error`, `outline` (Material hazır rolleri) | `ColorScheme` → `context.colors.primary` |
| `success`, `warning`, `info`, `brand` (Material'da yok) | Kendi `AppColors` `ThemeExtension` |

**ThemeMode wiring** — `themeMode: ThemeMode.system` OS'u izler; runtime toggle için küçük bir
`ThemeCubit` ile `ThemeMode` sür (bloc zaten projede):
```dart
MaterialApp(
  theme: AppTheme.light,        // light ColorScheme + extensions
  darkTheme: AppTheme.dark,     // dark ColorScheme + extensions
  themeMode: ThemeMode.system,  // veya state'ten gelen değer
);
```

---

## Typography & component yapısı

**Typography:** Material 3 type scale `TextTheme` 15 rol sunar (`displayLarge`, `titleLarge`,
`bodyMedium`, `labelSmall`...). 48h için **default `TextTheme`'e güven**, sadece gereken birkaç rolü
override et. Ayrı typography token sınıfı yazma (gerekmez). Erişim: `context.text.titleLarge`.

**Component organizasyonu (over-engineering olmadan):** Reusable widget'ları tek klasörde topla,
`AppButton`/`AppCard` konvansiyonu, her component **tek sorumluluk**.

```
lib/core/
  theme/
    app_colors.dart    # AppColors ThemeExtension (semantic)
    app_spacing.dart   # AppSpacing ThemeExtension (spacing/radius)
    app_theme.dart     # AppTheme.light / .dark (ColorScheme.fromSeed + extensions)
    theme_x.dart       # context.spacing / context.appColors getter'ları
  widgets/
    app_button.dart    # AppButton (variant, isLoading, onPressed)
    app_card.dart      # AppCard (child, onTap, padding)
    app_chip.dart      # AppChip (filter chip — Filter ekranı)
```

`AppButton` örneği — composition + `const` + token:
```dart
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, this.onPressed, this.isLoading = false});
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : Text(label),
    );
  }
}
```
Prensipler: **composition over inheritance** (Material'ı wrap et, extend etme), `const` constructor,
küçük odaklı widget.

---

## Popüler design system yaklaşımları (karşılaştırma)

| Yaklaşım | Nedir | Artı / Eksi | Pure-Dart, no-codegen, küçük app'e uygun mu? |
|---|---|---|---|
| **Material 3 (built-in)** | SDK içi DS; `ColorScheme.fromSeed`, `TextTheme`, hazır component | + Sıfır paket, erişilebilir, light/dark otomatik, idiomatic. − "Material" görünümü, brand taklidi zor | **Evet — temel bu** |
| **Custom DS on Material (VGV)** | Material üstüne `ThemeExtension` + token + `ThemeData` getter extension (+ büyük projede Widgetbook/golden) | + Ölçeklenir, tek kaynak. − Tam hali küçük app'e ağır | **Kısmen — token+extension+getter'ı al, Widgetbook/golden atla** |
| **theme_tailor** | `@TailorMixin` codegen ile ThemeExtension boilerplate üretir | + copyWith/lerp elle yazmazsın. − build_runner + 3 dependency, codegen | **Hayır — no-codegen kuralına aykırı, overkill** |
| **flutter_screenutil** | Tasarım boyutuna göre piksel ölçekleme (`.w`/`.h`/`.sp`) | + Piksel-perfect. − Ekstra paket; MediaQuery zaten yeter | **Hayır — 3 ekran mobil için gereksiz** |
| **forui / flutter_shadcn_ui** | shadcn-stili minimalist component kit | + Hazır modern görünüm. − Ekstra paket, kendi tema modeli, öğrenme | **Hayır — kendi 3 component daha hızlı/temiz** |
| **tokens → ThemeExtension → components** | Token'lar pure Dart, `extensions`'a bağlı, component context'ten tüketir | + En idiomatic, paketsiz, light/dark animasyonlu. − Boilerplate elle | **Evet — tam hedefimiz** |

---

## Bu app için öneri (pure-Dart, no-codegen, light/dark, 48h)

**Token'lar (tanımla):**
- `AppSpacing` ThemeExtension: `xs/sm/md/lg/xl` (4/8/16/24/32) + `radius` (12). Tüm padding/spacing/radius bundan.
- `AppColors` ThemeExtension: yalnızca Material'da olmayanlar — `success`, `warning`, `brand`
  (light + dark static). Geri kalan renkler `ColorScheme.fromSeed`'den.
- Typography: Material 3 default `TextTheme`; gerekirse 1-2 rol override. Ayrı typography sınıfı yazma.
- Duration/elevation token: **atla** — Material default yeter.

**Tema (kur):**
- `AppTheme.light` / `AppTheme.dark`: `ColorScheme.fromSeed(seed, brightness)` + `extensions:[AppSpacing(), AppColors.light/dark]`.
- `MaterialApp(theme, darkTheme, themeMode: ThemeMode.system)`. Manuel toggle istersen küçük `ThemeCubit`.
- `context.spacing` / `context.appColors` / `context.colors` / `context.text` getter'ları (tek dosya).

**Component'ler (yaz):**
- `AppButton`, `AppCard` (List/Detail kartları), `AppChip` (Filter filtreleri). Hepsi Material'ı wrap eder, token'larla beslenir.
- Bu üçü 3 ekrana yeter; fazlasını ekran yazarken ihtiyaç çıktıkça ekle.

**Atla (overkill):** codegen/theme_tailor, flutter_screenutil, forui/shadcn, Widgetbook, golden test,
atomic design tam katman hiyerarşisi, duration/elevation token sınıfları, fazla generic component.

**Maliyet:** ~5-7 dosya, UI'a başlamadan ~1-2 saat. Tek kaynak, light/dark animasyonlu, sıfır ekstra paket.

---

## Kaynaklar

- https://api.flutter.dev/flutter/material/ThemeExtension-class.html — Resmi API: `ThemeExtension<T>` tanımı, zorunlu `copyWith`/`lerp`, `ThemeData.extensions` + `Theme.of(context).extension<T>()`. (resmî, canlı)
- https://docs.flutter.dev/cookbook/design/themes — Resmi cookbook: `ColorScheme.fromSeed`, `TextTheme`, `Theme.of(context)`, theme override. (resmî)
- https://docs.flutter.dev/release/breaking-changes/new-color-scheme-roles — Material 3 2024 yeni renk rolleri ve `fromSeed` desteği. (resmî)
- https://docs.flutter.dev/ui/adaptive-responsive/general — Logical pixel / MediaQuery / LayoutBuilder; neden screenutil gerekmez. (resmî)
- https://www.christianfindlay.com/blog/flutter-mastering-material-design3 — `fromSeed`'e güven, override'dan kaçın, light/dark üretme. (M3 rehberi)
- https://verygood.ventures/blog/mastering-scalable-theming-for-custom-widgets/ — VGV pattern: ThemeExtension, style sınıfı, `ThemeData` getter extension, `WidgetStateProperty`. (30 Eylül 2025 — en güncel otoriter)
- https://www.widgetbook.io/blog/building-and-maintaining-high-quality-flutter-uis-with-a-design-system — DS'i katalogla yönetme (büyük ekip; bizde overkill).
- https://pub.dev/packages/theme_tailor — `@TailorMixin` codegen; build_runner gerektirir → no-codegen ile çelişir. (paket)
- https://flutter-shadcn-ui.mariuti.com/ — shadcn-stili Flutter kit. (alternatif; bizde gereksiz)
- https://dinkomarinac.dev/blog/flutter-design-systems-exploring-modern-alternatives-to-material-design/ — forui/Mix/Moon/shadcn karşılaştırması. (ekosistem bakışı)
- https://vibe-studio.ai/insights/creating-reusable-design-system-tokens-in-flutter-with-theme-extensions — Token'lar küçük/immutable/composable, domain bazında gruplama. (token mimarisi)
- https://dev.to/thanasistraitsis/mastering-custom-widget-themes-in-flutter-45b4 — ThemeExtension + `lerp` ile light/dark geçiş animasyonu.
- https://teachmeidea.com/flutter-reusable-ui-components/ + https://dev.to/bestaoui_aymen/how-to-create-reusable-custom-widgets-for-your-flutter-projects-15id — `/widgets` klasörü, `AppButton`/`AppCard` konvansiyonu, tek-sorumluluk, composition.

> **Doğrulama notu:** ThemeExtension (`copyWith`/`lerp`/`extensions`/`extension<T>()`) ve
> `ColorScheme.fromSeed` iddiaları doğrudan resmî Flutter API/cookbook ile; ölçeklenebilir theming
> pattern'i VGV (Eyl 2025) ile doğrulandı.
