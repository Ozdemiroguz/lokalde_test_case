# Clean Architecture + Bloc — Flutter Best Practices (2024-2025)

> **PROJE KARARI:** Bu projede **Clean Architecture + Bloc** kullanılacaktır. Bu doküman,
> seçilen yapının güncel best practice'lerini ve bu case'e uyarlanmış somut planını içerir.
> Araştırma tarihi: 2026-06-01. Kaynaklar dosya sonunda doğrulanmış URL'lerle listelenmiştir.
> Genel state-management karşılaştırması için bkz. [state-management.md](state-management.md).
>
> **Terminoloji notu:** Case'deki "Provider" = doktor/klinik/hastane (domain entity'si),
> `provider` paketi değil. Entity adını `HealthcareProvider` / `MedicalProvider` yapmak isim
> karışıklığını önler.
>
> **BAĞIMLILIK KURALI:** Mümkün olduğunca az paket; pure Dart / Flutter SDK önceliklidir;
> gerekirse kodu kendimiz yazarız. Tek çekirdek bağımlılık `flutter_bloc`. Bu dosyadaki
> "Result/Either", "freezed", "get_it/injectable" gibi öneriler — bkz.
> [dependency-policy.md](dependency-policy.md) — **eklenmez, pure Dart yazılır.**

## Özet / yaklaşım (TL;DR)

- **Katman kuralı (dependency rule):** Bağımlılıklar her zaman içeri doğru akar. `presentation → domain ← data`. `domain` katmanı saf Dart'tır, Flutter veya `data` katmanını tanımaz.
- **Klasör düzeni:** Feature-first: `lib/features/<feature>/{data,domain,presentation}` + paylaşılan `lib/core/...`. Bu 3 ekranlık app için tek bir `providers` feature'ı yeterli.
- **Cubit vs Bloc:** Basitlikten başlayın — **Cubit** ile başlayın, event akışı/transformasyon (debounce, throttle) gerekince **Bloc**'a geçin. VGV varsayılan olarak Cubit önerir. Bu case için **liste+filtre Cubit** ideal.
- **State modelleme:** Dart 3 **sealed class** (Initial/Loading/Success/Failure) tip-güvenli ve exhaustive `switch`. Filtre uygulanırken eski listeyi koruma gibi durumlarda **status enum + Equatable + nullable alanlar** daha pratik. İkisi de bloclibrary.dev'de meşru.
- **Result tipi:** `Either`/`fpdart` doğru ama 48 saatlik mock app için **overkill**. Pragmatik: repository içinde exception fırlat, Cubit'te `try/catch` ile `Failure`'a çevir.
- **DI:** Bloc ekosisteminde **`RepositoryProvider`/`MultiRepositoryProvider`** Flutter-native ve resmî teşvikli. `get_it`+`injectable` bu ölçek için **overkill**.
- **48 saatlik karar:** Use-case sınıflarını opsiyonel tut (repository çağrısı bire bir ise atlanabilir), `dartz`/`injectable`'ı atla, loading/empty/error/data state'lerini ve reusable widget'ları **kesinlikle** yap (puanlama burada).

---

## Katmanlar ve sorumluluklar

**Dependency Rule (Uncle Bob):** Kaynak kod bağımlılıkları yalnızca içe doğru, daha yüksek seviyeli politikalara işaret edebilir. İç katman, dış katmandaki hiçbir şeyin adını bile bilmemelidir. bloclibrary.dev architecture sayfası bunu üç katmana indirger: **Presentation → Business Logic (Bloc) → Data (Repository + Data Provider)**; her katman yalnızca bir altındakini tanır.

| Katman | Sorumluluk | Bağımlılık |
|---|---|---|
| **presentation** | UI (pages/widgets) + state management (Bloc/Cubit). State dinler, event/method tetikler. İş kuralı içermez. | `domain`'e bağımlı |
| **domain** | Saf Dart. **Entities** (iş nesneleri), **repository interface** (soyut sözleşme), opsiyonel **use cases**, **Failure** sınıfları. Flutter/`data` importu YOK. | Hiçbir şeye bağımlı değil (en içte) |
| **data** | **Models** (entity'yi extend/`toEntity`, JSON serialization), **data sources** (remote/local/mock), **repository implementation** (domain sözleşmesini doldurur, exception→Failure map'ler). | `domain`'e bağımlı |

- **Entity vs Model:** Entity domain'de yaşar, framework bağımsız, eşitlik mantığı taşır. Model data'da yaşar, `fromJson`/`toJson` serialization sorumluluğunu taşır ve genelde entity'yi extend eder veya `toEntity()` sağlar. Bu ayrım domain'i JSON/DB detaylarından izole eder.
- **Repository interface vs impl:** Soyut `abstract class XRepository` **domain**'de tanımlanır (Dependency Inversion); somut `XRepositoryImpl` **data**'da yer alır ve data source'ları çağırır. Böylece domain, verinin nereden geldiğini bilmez.
- **Use case:** Tek bir iş eylemini kapsüller (`UseCase<ReturnType, Params>` çağrılabilir sınıf). Presentation ile domain arasındaki tek tünel olarak konumlanır; ancak tek satırlık delegasyon ise tartışmalı/opsiyoneldir (aşağıda "pragmatik plan").

---

## Önerilen klasör yapısı (bu 3 ekranlık providers app için)

Feature-first, tek feature (`providers`).

```
lib/
├── main.dart
├── app/
│   ├── app.dart                      # MaterialApp + MultiRepositoryProvider
│   └── router.dart                   # go_router / Navigator rotaları (3 ekran)
├── core/
│   ├── error/
│   │   ├── exceptions.dart           # CacheException, DataException...
│   │   └── failures.dart             # Failure (sealed): NotFound, Unknown...
│   ├── theme/app_theme.dart
│   └── widgets/                      # uygulama geneli reusable widget'lar
│       ├── app_error_view.dart       # retry butonlu hata görünümü
│       ├── app_loading_view.dart
│       └── app_empty_view.dart
└── features/
    └── providers/
        ├── data/
        │   ├── datasources/
        │   │   └── providers_local_data_source.dart   # mock JSON / asset
        │   ├── models/
        │   │   └── provider_model.dart                # fromJson + toEntity
        │   └── repositories/
        │       └── providers_repository_impl.dart     # exception→Failure
        ├── domain/
        │   ├── entities/
        │   │   ├── provider.dart                       # HealthcareProvider
        │   │   └── provider_filter.dart                # filtre kriterleri
        │   ├── repositories/
        │   │   └── providers_repository.dart           # abstract
        │   └── usecases/                               # OPSİYONEL
        │       └── get_providers.dart
        └── presentation/
            ├── cubit/
            │   ├── providers_cubit.dart
            │   └── providers_state.dart
            ├── pages/
            │   ├── providers_list_page.dart            # Ekran 1
            │   ├── providers_filter_page.dart          # Ekran 2 (veya sheet)
            │   └── provider_detail_page.dart           # Ekran 3
            └── widgets/
                ├── provider_card.dart
                └── provider_filter_form.dart
```

Not: Filtre ayrı ekran yerine bottom sheet/dialog olabilir; o zaman `providers_filter_page.dart` yerine `widgets/provider_filter_sheet.dart`. Çoklu feature olmadığından `core` hafif tutulmalı (over-engineering puanı düşürür).

---

## Bloc/Cubit best practices (2024-2025)

**Cubit vs Bloc seçimi (bloclibrary.dev/faqs):**
- **Cubit** ile başlayın: daha az boilerplate, `emit(...)` ile doğrudan state üretimi. Cubit public metotları yalnızca `void`/`Future<void>` dönmeli (state'i `emit` ile yayar).
- **Bloc**'a geçin: birden çok event türü, event sıralaması/transformasyonu (debounce ile arama, throttle, `concurrent`/`sequential` event handling), ya da event traceability gerekince. Bloc, gelen **event**'leri giden **state**'lere dönüştürür.
- Bu case: liste yükleme + arama/filtre → **Cubit** yeterli (filtre debounce'u isterseniz Bloc).

**Naming conventions (bloclibrary.dev/naming-conventions):**
- **Events — geçmiş zaman (past tense)**, çünkü event bloc açısından "olmuş bir şeydir". Pattern: `BlocSubject` + (opsiyonel `Noun`) + `Verb (past tense)`. Örn: `ProvidersFetched`, `ProviderFilterApplied`, `LoginButtonPressed`.
- **States — isim (noun)**, anlık snapshot. Tek base sınıf kullanılıyorsa `BlocSubject + Status` enum'u + `BlocSubject + State`. Subclass yaklaşımı için suffix: `Initial`, `InProgress` (veya `Loading`), `Success`, `Failure`.
- Bloc/Cubit instance'larını ayrı Dart dosyalarında tanımlayın (inline etmeyin).

**Sealed states (Dart 3) vs Equatable:**
- **Sealed class:** Derleyici tüm alt tipleri bilir → UI'daki `switch` exhaustive olur, yeni state eklenip handle edilmezse **derleme hatası** verir. Birbirini dışlayan durumlar (initial/loading/success/failure) için ideal.
- **Status enum + Equatable (tek sınıf):** Daha az satır, tüm alanlara erişim kolay; tip-güvenli değil, nullable alanlar gerekir. **Eski veriyi korurken** (hata snackbar'ı gösterip listeyi ekranda tutmak, "filtre uygulanırken eski listeyi göster") avantajlı.
- Sealed kullanırsanız bile değer eşitliği için alt sınıflarda `Equatable` ekleyin (gereksiz rebuild'leri önler).

**Builder/Listener/Consumer:**
- `BlocBuilder`: yalnızca UI'yi state'e göre çizer (yan etki yok).
- `BlocListener`: navigasyon, snackbar, dialog gibi **yan etkiler** (build'de yapılmamalı).
- `BlocConsumer`: ikisini birden gerekince.
- `buildWhen`/`listenWhen`: yalnızca ilgili state geçişlerinde rebuild/react ederek performans optimize eder.

**Scoping & provider:**
- `BlocProvider`'ı bloc'un kullanıldığı subtree'ye **mümkün olduğunca yakın** scope'layın.
- Birden çok bloc/repo için `MultiBlocProvider` / `MultiRepositoryProvider`.
- Var olan bir bloc'u alt ağaca taşımak için `BlocProvider.value`.

---

## State modelleme (loading/empty/error/data) + filtre

Liste + filtre için **status enum + Equatable** yaklaşımı (filtre uygulanırken eski listeyi koruyabilmek için pratik):

```dart
// providers_state.dart
enum ProvidersStatus { initial, loading, success, failure }

class ProvidersState extends Equatable {
  const ProvidersState({
    this.status = ProvidersStatus.initial,
    this.providers = const [],
    this.filter = const ProviderFilter.empty(),
    this.failure,
  });

  final ProvidersStatus status;
  final List<HealthcareProvider> providers; // filtrelenmiş sonuç
  final ProviderFilter filter;
  final Failure? failure;

  bool get isEmpty =>
      status == ProvidersStatus.success && providers.isEmpty;

  ProvidersState copyWith({
    ProvidersStatus? status,
    List<HealthcareProvider>? providers,
    ProviderFilter? filter,
    Failure? failure,
  }) =>
      ProvidersState(
        status: status ?? this.status,
        providers: providers ?? this.providers,
        filter: filter ?? this.filter,
        failure: failure ?? this.failure,
      );

  @override
  List<Object?> get props => [status, providers, filter, failure];
}
```

```dart
// providers_cubit.dart
class ProvidersCubit extends Cubit<ProvidersState> {
  ProvidersCubit(this._repository) : super(const ProvidersState());
  final ProvidersRepository _repository;

  List<HealthcareProvider> _all = const [];

  Future<void> loadProviders() async {
    emit(state.copyWith(status: ProvidersStatus.loading));
    try {
      _all = await _repository.getProviders();
      emit(state.copyWith(
        status: ProvidersStatus.success,
        providers: _applyFilter(_all, state.filter),
      ));
    } on Exception catch (e) {
      emit(state.copyWith(
        status: ProvidersStatus.failure,
        failure: mapExceptionToFailure(e),
      ));
    }
  }

  void applyFilter(ProviderFilter filter) {
    // veri yeniden çekilmez; mevcut liste filtrelenir
    emit(state.copyWith(
      filter: filter,
      providers: _applyFilter(_all, filter),
      status: ProvidersStatus.success,
    ));
  }

  List<HealthcareProvider> _applyFilter(
    List<HealthcareProvider> source,
    ProviderFilter f,
  ) =>
      source.where(f.matches).toList();
}
```

UI'da: `BlocBuilder` + `state.status`/`state.isEmpty` ile **loading / empty / error(retry) / data** dört yolu ayrı ayrı render edin; retry butonu `cubit.loadProviders()` çağırır.

**Alternatif — sealed (Dart 3)**, durumlar birbirini dışlıyorsa:
```dart
sealed class ProvidersState {}
final class ProvidersInitial extends ProvidersState {}
final class ProvidersLoading extends ProvidersState {}
final class ProvidersSuccess extends ProvidersState {
  ProvidersSuccess(this.providers, this.filter);
  final List<HealthcareProvider> providers;
  final ProviderFilter filter;
}
final class ProvidersFailure extends ProvidersState {
  ProvidersFailure(this.failure);
  final Failure failure;
}
// UI: switch (state) { case ProvidersLoading(): ...; case ProvidersSuccess(:final providers): ... }
```

---

## Data katmanı: hata yönetimi & Result

**Topluluk duruşu (2024-2025):**
- `dartz`: en popüler ama **dokümantasyon zayıf**, bazı tipler eksik. Yeni projelerde önerilmiyor.
- `fpdart`: daha iyi dokümante, aktif bakım. Code with Andrea `Either`'ı exception'a tercih ediyor (hatalar tip imzasında açık, handle edilmezse derlenmez), ama bunu **orta/büyük** layered app'ler için konumluyor.
- Sealed `Result<T>`: harici paket olmadan, Dart 3 ile aynı tip-güvenliğin hafif versiyonu.

**Failure sınıfları (domain) + mapping (data):**
```dart
// core/error/failures.dart
sealed class Failure {
  const Failure(this.message);
  final String message;
}
class NotFoundFailure extends Failure { const NotFoundFailure() : super('Not found'); }
class DataFailure extends Failure { const DataFailure([super.m = 'Data error']); }
class UnknownFailure extends Failure { const UnknownFailure([super.m = 'Something went wrong']); }

// data katmanında: exception → Failure
Failure mapExceptionToFailure(Object e) => switch (e) {
  CacheException() => const DataFailure('Cache error'),
  FormatException() => const DataFailure('Bad data format'),
  _ => const UnknownFailure(),
};
```

**Bu mock app için pragmatik seçim:** Repository impl içinde data source **exception fırlatsın**; repository ya bu exception'ı `Failure`'a çevirip `Result`/`Either` döndürür **ya da** (daha hızlı) exception'ı yukarı bırakır ve **Cubit `try/catch`** ile `Failure`'a map'ler. 48 saatte `fpdart` eklemek ekstra boilerplate getirir; **gerekli değil**.

---

## Dependency injection

- **Resmî Flutter tavsiyesi:** `package:provider` (Compass örnek app, "teams at Google recommend using package:provider"). `get_it`'ten hiç bahsedilmez.
- **Bloc ekosistemi:** `RepositoryProvider`/`MultiRepositoryProvider` (provider üzerine kurulu) Bloc'un tercih ettiği, **Flutter-native** ve scope/lifecycle açısından **şeffaf** çözümdür.
- **get_it + injectable:** Güçlü ama code-generation ile çok kod üretir; yalnızca büyük/karmaşık projelerde mantıklı. Bu case için overkill.

**Bu case için önerilen:**
```dart
// app/app.dart
MultiRepositoryProvider(
  providers: [
    RepositoryProvider<ProvidersRepository>(
      create: (_) => ProvidersRepositoryImpl(
        ProvidersLocalDataSource(), // mock
      ),
    ),
  ],
  child: BlocProvider(
    create: (ctx) =>
        ProvidersCubit(ctx.read<ProvidersRepository>())..loadProviders(),
    child: const ProvidersListPage(),
  ),
);
```
Cubit'i kullanıldığı subtree'ye yakın scope'layın; detay ekranına seçili provider'ı route argümanı ile geçin (ayrı bloc gerekmez).

---

## Bu case için pragmatik plan (48h)

**Kesinlikle yap (puanlama doğrudan burada):**
- Feature-first `providers` klasör yapısı + `core/` (hafif). Temiz katman ayrımı, domain'de abstract repository, data'da impl.
- Entity ↔ Model ayrımı + `toEntity()`; mock veri asset/JSON'dan okunsun (null/missing-data handling'i göstermek için bazı alanları nullable yapın, UI'da güvenli ele alın).
- **Loading / empty / error(retry) / data** dört state — `ProvidersCubit` + Equatable status state. Filtre ayrı ekran/sheet, veriyi yeniden çekmeden client-side filtrele.
- Reusable widget'lar: `ProviderCard`, `AppErrorView` (retry), `AppLoadingView`, `AppEmptyView`.
- `RepositoryProvider` + `BlocProvider` ile DI; `BlocBuilder`/`BlocListener` doğru ayrımı.
- `Failure` sınıfları + exception→Failure mapping (Cubit `try/catch`).
- Offline/retry bonusu: retry butonu ücretsiz; mock data zaten offline.
- En az birkaç **bloc_test** (Cubit) + bir-iki widget test → bonus puan.

**Atla / overkill:**
- `dartz`/`fpdart` `Either` — gerekmez; exception + Cubit catch yeterli.
- `get_it` + `injectable` — gereksiz boilerplate; `RepositoryProvider` kullan.
- Use-case sınıfları — repository çağrısı bire bir delegasyonsa **atlanabilir**; Clean Architecture hakimiyeti göstermek için tek bir `GetProviders` use-case düşük maliyetli artı puandır (içinde gerçek filtre/sıralama mantığı yoksa zorunlu değil).
- Bloc (event'li) — basit liste/filtre için Cubit yeterli; debounce'lu arama eklemiyorsanız gerek yok.
- Çoklu feature klasörleri, aşırı `core` soyutlamaları, freezed code-gen (manuel sealed/Equatable yeterli; kurulum süresi 48h'de risk).

---

## Kaynaklar

- **Bloc — Naming Conventions** — https://bloclibrary.dev/naming-conventions/ — Event'ler past tense, state'ler noun, suffix konvansiyonu, status enum. (resmî, güncel)
- **Bloc — Architecture** — https://bloclibrary.dev/architecture/ — Presentation/Business Logic/Repository/Data Provider katmanları, her katman yalnızca alttakini tanır. (resmî)
- **Bloc — Modeling State** — https://bloclibrary.dev/modeling-state/ — Tek base class + status enum vs ayrı state sınıfları; ikisinin de meşru olduğu. (resmî)
- **Bloc — FAQs** — https://bloclibrary.dev/faqs/ — Cubit vs Bloc seçimi, Cubit metotları `void`/`Future<void>`, Bloc event→state. (resmî)
- **Bloc — Concepts** — https://bloclibrary.dev/bloc-concepts/ — Event/State/transition temelleri. (resmî)
- **Flutter Docs — App Architecture: Dependency Injection** — https://docs.flutter.dev/app-architecture/case-study/dependency-injection — "teams at Google recommend using package:provider"; katmanlar arası iletişim kuralları. (resmî, güncel)
- **Code with Andrea — Functional Error Handling with Either & fpdart** — https://codewithandrea.com/articles/functional-error-handling-either-fpdart/ — `Either` vs exception tradeoff'ları, orta/büyük app konumlandırması. (güncelleme Aug 11, 2022)
- **fpdart (pub.dev)** — https://pub.dev/packages/fpdart — Aktif bakımlı FP paketi, `Either`/`TaskEither`. (paket)
- **fpdart GitHub (Sandro Maglione)** — https://github.com/SandroMaglione/fpdart — dartz'ın doküman/tip eksiklerine karşı konumlanma. (repo)
- **VGV — Flutter starter app: Very Good Core & CLI** — https://verygood.ventures/blog/flutter-starter-app-very-good-core-cli/ — Feature = view + cubit/bloc; feature-based yapı, varsayılan Cubit. (VGV)
- **Very Good CLI docs** — https://cli.vgv.dev/ — Feature-first scaffolding, very_good_analysis lint, bloc mimarisi. (VGV)
- **dev.to (skntin) — Clean Architecture with BLoC: A Practical Guide** — https://dev.to/skntin/clean-architecture-with-bloc-in-flutter-a-practical-guide-5b4d — Somut feature-first ağaç, entity vs model, abstract repo vs impl. (topluluk, 2024)
- **dev.to (marwamejri) — Flutter Clean Architecture [1]** — https://dev.to/marwamejri/flutter-clean-architecture-1-an-overview-project-structure-4bhf — Katman sorumlulukları, usecase tüneli. (topluluk)
- **Medium (Alexis Valencia) — flutter_bloc with sealed (Dart3) class state** — https://medium.com/@alexisAvalencia/flutter-bloc-with-sealed-dart3-class-state-4697554d83f7 — Sealed state + exhaustive switch, derleme zamanı garantisi. (topluluk)
- **sungod.hashnode.dev — One State to Rule Them All** — https://sungod.hashnode.dev/one-state-flutter-bloc — Tek state + status enum yaklaşımının artı/eksileri. (topluluk)
- **DEV — Approaches to dependency injection in Flutter (ptrbrynt)** — https://dev.to/ptrbrynt/approaches-to-dependency-injection-in-flutter-4311 — get_it/injectable vs Provider; Bloc için provider tercihi. (topluluk)
- **LogRocket — DI in Flutter using GetIt and Injectable** — https://blog.logrocket.com/dependency-injection-flutter-using-getit-injectable/ — get_it+injectable kurulumu ve code-gen maliyeti. (referans)
- **Uncle Bob — The Clean Architecture** — https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html — Dependency Rule: bağımlılıklar yalnızca içe doğru. (kaynak prensip)

> **Doğrulama notu:** Cubit-vs-Bloc, event past-tense / state noun konvansiyonu ve tek-sınıf+enum
> vs ayrı-sınıf state modelleme iddiaları bloclibrary.dev sayfalarıyla; DI önerisi resmî Flutter
> docs ile; `Either`/fpdart duruşu Code with Andrea ile çapraz doğrulandı.
