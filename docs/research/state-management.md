# Flutter State Management — Güncel Best Practices (2024-2025)

> **PROJE KARARI (2026-06-01):** Bu projede **Clean Architecture + Bloc** kullanılacaktır.
> Bu doküman karşılaştırma/araştırma kaydı olarak korunmaktadır; seçilen yapının ayrıntılı
> best practice'leri için bkz. [clean-architecture-bloc.md](clean-architecture-bloc.md).

> Araştırma notu — MediFinder / Provider Search case study için.
> Tarih: 2026-06-01. Kaynaklar dosya sonunda, doğrulanmış URL'lerle listelenmiştir.
>
> **Not:** Case study'deki "Provider" = doktor/klinik/hastane (domain nesnesi),
> `provider` paketi değil. State management için kütüphane serbest;
> case yalnızca "state yönetimi yaklaşımı" + loading/empty/error + null/eksik veri
> ele alışını puanlıyor.

## Özet tavsiye (TL;DR)

Bu 3 ekranlı, mock-data, backend'siz, 48 saatlik vaka çalışması için
**codegen'li Riverpod (`@riverpod` + `AsyncNotifier` + `AsyncValue`)** en dengeli seçimdir:
loading/error/data durumlarını `AsyncValue` ile bedavaya modeller, `when()` ile UI'da üç
durumu (ve empty'yi `value.isEmpty` ile) zahmetsiz ayırırsın, `BuildContext`'e bağımlı
değildir, test edilebilir ve production kalitesinde görünür — ama Bloc'un event/state
boilerplate'i kadar zaman yemez. Riverpod'a aşina değilsen, **Cubit + sealed state sınıfları**
ikinci en iyi pragmatik seçenektir (açık, okunabilir, jüriye "state'i ben modelledim" mesajını
net verir). **Bloc'un tam event-driven hali bu ölçek için overkill**, **`provider` paketi**
modern projeler için artık geri planda, ham **`setState`** ise loading/error/empty'yi elle
yönetmek zorunda bırakacağı için bu vakanın değerlendirme kriterleri açısından zayıf kalır.

> Not: Riverpod resmi dokümanı codegen'i "zaten build_runner kullanıyorsan" diye önerir;
> freezed/json_serializable zaten kullanacaksan codegen'i aç, kullanmayacaksan elle
> (`AsyncNotifierProvider`) yazman da tamamen geçerli.

## Seçenekler karşılaştırması

| Seçenek | Öğrenme eğrisi | Boilerplate | Loading/Error modeli | Ne zaman kullan |
|---|---|---|---|---|
| **Riverpod 2.x/3.x** (codegen'li) | Orta | Düşük (codegen ile çok düşük) | `AsyncValue<T>` built-in (loading/error/data + `when()`); `AsyncValue.guard()` | Compile-time güvenlik, `BuildContext`'siz erişim, async veri, test edilebilirlik isteyen MVP→büyük projeler. 2024-25'in fiili genel-amaç tavsiyesi. |
| **Bloc / Cubit** | Bloc yüksek, Cubit orta | Bloc yüksek (event+state sınıfları), Cubit orta | Elle `sealed`/`Equatable` state sınıfları (Loading/Error/Loaded); `BlocBuilder`/pattern matching | Büyük ekip, sıkı katman ayrımı, denetlenebilir/öngörülebilir akış, enterprise. Cubit hafif alternatif. |
| **`provider` paketi** | Düşük | Düşük-orta | Elle: `ChangeNotifier` içinde durum enum/flag + `Selector`/`Consumer` | InheritedWidget'i sarmalayan basit DI/state; küçük uygulamalar. Modern projelerde büyük ölçüde Riverpod'a yerini bıraktı. |
| **setState / ValueNotifier** | En düşük | En düşük | Tamamen elle (`bool isLoading`, `Object? error`, `List` boş mu) | Tek widget'a özgü, kısa ömürlü (ephemeral) yerel UI state. Ekranlar arası paylaşılan/async state için yetersiz. |

## Her seçenek detay

### Riverpod (2.x → 3.0)
- **Resmi tavsiye nüansı:** Riverpod dokümanı codegen'i (`@riverpod` + build_runner) yalnızca "zaten kod üretimi kullanıyorsan (freezed, json_serializable)" önerir; aksi halde derleme yavaşlığı nedeniyle "sadece Riverpod için başlatmaya değmeyebilir" der — yani codegen opsiyoneldir, zorunlu değil. https://riverpod.dev/docs/concepts/about_code_generation
- **Codegen avantajları:** daha iyi/okunur sözdizimi, `family` yerine fonksiyon parametreleri (named/optional/default destekli), **codegen'de provider'lar varsayılan `autoDispose`**. https://riverpod.dev/docs/concepts/about_code_generation
- **Async state için `AsyncNotifier`:** `build()` içinde `FutureOr<T>` döndür; mutasyonlarda `state = const AsyncLoading();` sonra `state = await AsyncValue.guard(() => repo.fetch());` deseni (try/catch'i otomatik `AsyncError`'a çevirir). UI'da `ref.watch(...).when(data:, loading:, error:)`. https://codewithandrea.com/articles/flutter-riverpod-async-notifier/
- **`ref.watch` vs `ref.read`:** `build()` içinde reaktif gözlem için `watch`, callback/lifecycle içinde tek-seferlik için `read`; rebuild'i daraltmak için `select()`. https://codewithandrea.com/articles/flutter-state-management-riverpod/
- **Riverpod 3.0 (Eylül 2025):** `Notifier`/`AsyncNotifier` tek sınıfta birleşti (artık AutoDispose/Family varyant sınıfları yok), **`AsyncValue` artık `sealed`** (exhaustive pattern matching), `valueOrNull` → `value`, opsiyonel offline persistence, mutations, otomatik retry. 2.x desenleri büyük ölçüde geçerli; migrasyon rehberi mevcut. https://riverpod.dev/docs/whats_new
- Pub.dev'de Flutter Favorite statüsündeki tek genel-amaç state management paketi olması, 2024-25 tavsiye ağırlığını destekler.

### Bloc / Cubit
- **Cubit vs Bloc:** Cubit imperatif (metot çağır → `emit(state)`), Bloc event-driven (event gönder → state'e dönüştür). Pratik öneri: sunum mantığı için Cubit, karmaşık domain mantığı için Bloc. https://bloclibrary.dev/architecture/
- **Equatable:** State sınıflarında `Equatable` kullan → ardışık eşit state'lerde gereksiz rebuild'leri engeller ve unit test kolaylaşır. Eşit state'in art arda birden çok geçiş tetiklemesini istiyorsan `Equatable` kullanma. Liste/Map alanlarında `List.of`/`Map.of` ile kopyala. https://bloclibrary.dev/faqs/
- **Sealed state'ler:** Dart 3 `sealed class` (veya Freezed union) ile tüm olası durumları (Initial/Loading/Loaded/Error) açıkça tanımla → exhaustive pattern matching, runtime hata riski düşer. https://makb.medium.com/utilizing-flutter-bloc-with-cubit-and-sealed-class-for-robust-state-management-a124f94135b0
- **Naming conventions:** Event'ler geçmiş zaman (olmuş şey), state'ler isim (anlık görüntü), başlangıç state'i `Subject + Initial`. Büyük/çok kişili projelerde önerilir, opsiyonel. https://bloclibrary.dev/naming-conventions/
- **Cubit metot kuralı:** Public metotlar genelde `void` veya `Future<void>` döndürmeli (yalnızca state değişikliği tetiklemek için). https://bloclibrary.dev/faqs/

### `provider` paketi
- `InheritedWidget`'i ergonomik bir API ile sarmalar; basit DI ve `ChangeNotifier` tabanlı state için iyi. Loading/error'ı elle modellersin (ör. `ChangeNotifier` içinde durum enum'u). Hedefli rebuild için `Selector`/`Consumer`.
- **Önemli düzeltme:** Eski "Flutter ekibi yeni başlayanlara provider'ı önerir" söylemi artık güncel resmi sayfada **yok** (aşağıya bakın). 2024-25'te yeni projelerde büyük ölçüde Riverpod'a (aynı yazarın halefi) bırakmıştır. https://medium.com/easy-flutter/bloc-vs-riverpod-vs-provider-the-ultimate-flutter-state-management-guide-for-2025-603b424d5940

### setState / ValueNotifier
- Resmi konum: `setState` "widget'a özgü, ephemeral state için düşük seviye yaklaşım"; `ValueNotifier`/`ListenableBuilder` ve `InheritedNotifier` "yalnızca Flutter API'leriyle" bir yaklaşım. https://docs.flutter.dev/data-and-backend/state-mgmt/options
- **Resmi öğrenme yolu**, paket önermeden built-in temeli öğretir: `ChangeNotifier` ile app state güncelle + `ListenableBuilder` ile UI güncelle. https://docs.flutter.dev/get-started/fundamentals/state-management

### Resmi Flutter dokümanının gerçek konumu (doğrulandı)
- **"Approaches to state management" sayfası (güncelleme 2026-05-05) nötrdür**: artık belirli bir paketi (Provider dâhil) ismen önermez; kullanıcıyı pub.dev'deki `#state-management` topic'ine yönlendirir ve "en iyi seçim uygulamanın karmaşıklığına, ekibin tercihlerine ve çözmen gereken probleme bağlı" der. Yani internette çok tekrarlanan "resmi dokümanlar başlangıç için provider öneriyor" iddiası bugünkü sayfaya göre **güncelliğini yitirmiştir.** https://docs.flutter.dev/data-and-backend/state-mgmt/options
- **"Guide to app architecture" (güncelleme 2026-05-05):** Resmi mimari tavsiyesi **MVVM + katmanlı yapı** — UI katmanı (View + ViewModel), Data katmanı (Repository + Service), opsiyonel Domain katmanı (use-case). View'larda iş mantığı olmaz; ViewModel repository verisini UI state'e çevirir ve command'ler sunar; Repository tek doğruluk kaynağıdır. **Belirli bir state management paketi önermez.** https://docs.flutter.dev/app-architecture/guide

## Loading / Empty / Error / Data modelleme

### Desen A — Riverpod `AsyncValue` (en az kod)
```dart
@riverpod
class ProvidersList extends _$ProvidersList {
  @override
  Future<List<Provider>> build() => ref.read(providerRepoProvider).fetchAll();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(providerRepoProvider).fetchAll());
  }
}

// UI — loading/error/data + empty:
ref.watch(providersListProvider).when(
  loading: () => const CircularProgressIndicator(),
  error:   (e, _) => ErrorView(message: '$e'),
  data:    (items) => items.isEmpty
      ? const EmptyView()
      : ProviderListView(items: items),
);
```
`AsyncValue.guard` try/catch'i otomatik `AsyncError`'a çevirir; null/eksik veri repository'de
domain modele map'lerken ele alınır. (Riverpod 3.0'da `AsyncValue` sealed olduğu için `switch`
ile de eşleştirebilirsin.)

### Desen B — Sealed state sınıfları (Bloc/Cubit ya da saf Dart 3)
```dart
sealed class ProvidersState {}
class ProvidersLoading extends ProvidersState {}
class ProvidersError   extends ProvidersState { final String message; ProvidersError(this.message); }
class ProvidersData    extends ProvidersState { final List<Provider> items; ProvidersData(this.items); }

// UI — exhaustive pattern matching, empty dahil:
switch (state) {
  ProvidersLoading()      => const CircularProgressIndicator(),
  ProvidersError(:final message) => ErrorView(message: message),
  ProvidersData(:final items)    =>
      items.isEmpty ? const EmptyView() : ProviderListView(items: items),
};
```
Bloc tarafında state sınıflarına `Equatable` eklemek gereksiz rebuild'leri engeller. Empty ya
ayrı bir `ProvidersEmpty` state'i ya da `ProvidersData(items.isEmpty)` ile modellenir.

### Null / eksik-veri kuralı
Modelleri repository'de oluştururken null'ı sınırda yakala: zorunlu alanlar için `?? defaultValue`,
opsiyonel alanlar için nullable tipler ve UI'da `text ?? '—'` gibi fallback. Böylece state objesine
ulaşan veri her zaman güvenli olur.

## Bu case için öneri

**Öneri:** **Riverpod + `AsyncNotifier`/`FutureProvider` + `AsyncValue`** kullan. Gerekçeler:
- Vaka açıkça **loading/empty/error** ve **null/eksik veri** ele alışını puanlıyor. `AsyncValue.when()`
  bu üç durumu tek satırda ve idiomatik biçimde verir; empty'yi `data` içinde `items.isEmpty` ile
  ekleyerek tüm matrisi net gösterirsin — jüriye "durum modellemesini biliyorum" mesajını en temiz
  şekilde iletir.
- Filtre ekranı için filtre kriterini bir `Notifier`/`StateProvider`'da tut, liste provider'ı bunu
  `ref.watch` ile dinlesin → filtreleme reaktif ve test edilebilir olur; `family` (veya codegen
  fonksiyon parametresi) ile detay ekranına `id` geçir.
- `BuildContext` bağımsız, mock repository'yi `ProviderScope` override ile değiştirip kolayca
  test/edebilirsin.
- **Codegen kararı:** freezed/json_serializable'ı zaten kullanacaksan `@riverpod` codegen'i aç
  (boilerplate minimum, autoDispose bedava). Açmak istemezsen elle
  `AsyncNotifierProvider`/`FutureProvider.family` tamamen geçerli ve 48 saate daha az risk ekler.
  İkisi de production kalitesinde kabul edilir.

**Riverpod'a hiç aşina değilsen:** **Cubit + sealed state** ikinci tercih — açık, okunur, az sürpriz.
Tek bir `ProvidersCubit` (load/filter metotları) + sealed state yeterli.

**Overkill olanlar (bu ölçekte yapma):**
- **Tam Bloc (event sınıfları)** — 3 ekran ve mock data için event/state ikilisi gereksiz boilerplate; Cubit zaten yeterli.
- **Resmi MVVM mimarisinin tam katmanlı hali** (ayrı Domain/use-case katmanı, çok sayıda service soyutlaması) — mock data + 48 saat için fazla; ince bir `Repository` + provider/notifier katmanı yeterli ve yine de mimari olgunluk gösterir.
- **Riverpod 3.0'ın offline persistence / mutations / retry** gibi deneysel özellikleri — bu vakada gereksiz.
- **`provider` paketini yeni baştan seçmek** veya saf **`setState`** ile async + paylaşılan state yönetmek — değerlendirme kriterleri açısından zayıf kalır.

## Kaynaklar

- https://docs.flutter.dev/data-and-backend/state-mgmt/options — Resmi "Approaches to state management" sayfası; built-in seçenekler (setState, ValueNotifier/InheritedNotifier, InheritedWidget), nötr tavsiye, pub.dev topic yönlendirmesi. Güncelleme: 2026-05-05. (Doğrulandı: artık Provider'ı ismen önermiyor.)
- https://docs.flutter.dev/app-architecture/guide — Resmi mimari rehberi; MVVM + UI/Data/(opsiyonel)Domain katmanları, ViewModel/Repository/Service rolleri; belirli paket önermez. Güncelleme: 2026-05-05.
- https://docs.flutter.dev/get-started/fundamentals/state-management — Resmi öğrenme yolu; ChangeNotifier + ListenableBuilder ile built-in shared state temeli.
- https://riverpod.dev/docs/concepts/about_code_generation — Codegen'in opsiyonelliği, `@riverpod` avantajları, autoDispose-by-default, family→fonksiyon parametresi. (Riverpod resmi)
- https://riverpod.dev/docs/whats_new — Riverpod 3.0 (≈Eylül 2025) yenilikleri: Notifier birleşmesi, sealed `AsyncValue`, `value` adlandırması, offline persistence/mutations/retry. (Riverpod resmi)
- https://codewithandrea.com/articles/flutter-riverpod-async-notifier/ — AsyncNotifier/Notifier + codegen best practices, `AsyncValue.guard`, `when()` deseni. (Code with Andrea; güncelleme 2023-03-08)
- https://codewithandrea.com/articles/flutter-state-management-riverpod/ — Riverpod 2.0 provider tipleri seçim rehberi, `ref.watch`/`ref.read`, family, autoDispose, select. (Code with Andrea; 2022-10-28, Riverpod 2.0)
- https://bloclibrary.dev/faqs/ — Bloc resmi FAQ: Equatable ne zaman kullanılır/kullanılmaz, List.of/Map.of, cubit metotları void/Future<void>.
- https://bloclibrary.dev/architecture/ — Bloc resmi mimari: Cubit vs Bloc, sunum vs domain mantığı ayrımı.
- https://bloclibrary.dev/naming-conventions/ — Bloc resmi naming conventions: event geçmiş zaman, state isim, `Subject+Initial`.
- https://makb.medium.com/utilizing-flutter-bloc-with-cubit-and-sealed-class-for-robust-state-management-a124f94135b0 — Cubit + Dart 3 sealed class ile state modelleme; exhaustive matching.
- https://nurobyte.medium.com/flutter-state-management-in-2025-riverpod-vs-bloc-vs-signals-8569cbbef26f — 2025 karşılaştırma: Riverpod vs Bloc vs Signals, kullanım senaryoları. (2025)
- https://medium.com/easy-flutter/bloc-vs-riverpod-vs-provider-the-ultimate-flutter-state-management-guide-for-2025-603b424d5940 — 2025 genel karşılaştırma; provider'ın geri planda kalması. (2025)
- https://foresightmobile.com/blog/best-flutter-state-management — Riverpod'un pub.dev'de tek Flutter Favorite genel-amaç state paketi olduğu ve 2026 tavsiye konumu. (2026)

> **Kaynak güvenilirliği notu:** Resmi konum iddiaları doğrudan docs.flutter.dev ve
> riverpod.dev/bloclibrary.dev primer kaynaklarından doğrulandı. İnternette yaygın "resmi
> dokümanlar başlangıç için Provider öneriyor" ifadesi, güncel resmi sayfaya (2026-05-05) göre
> **artık geçerli değildir**. Code with Andrea Riverpod yazıları 2022-23 tarihli olsa da desenler
> (AsyncNotifier, AsyncValue, guard, when) 2.x/3.x'te hâlâ idiomatic.
