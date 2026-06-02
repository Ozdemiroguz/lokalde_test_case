import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/domain/usecases/get_provider_by_id.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_state.dart';
import 'package:medifinder/features/providers/presentation/pages/provider_detail_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  group('ProviderDetailPage', () {
    testWidgets('renders rich doctor details and a compact organization card', (
      tester,
    ) async {
      final doctor = _richDoctor();

      await _pumpDetail(tester, provider: doctor);

      expect(find.text('Dr. Ada Yilmaz'), findsOneWidget);
      expect(find.text(_Text.contact), findsOneWidget);
      expect(find.text('+90 212 000 00 00'), findsOneWidget);
      expect(find.text('ada@clinic.test'), findsOneWidget);
      expect(find.text('Istanbul, Türkiye'), findsAtLeastNWidgets(1));

      await _expectText(tester, _Text.about);
      await _expectText(tester, 'Clear diagnosis and practical follow-up.');
      await _expectText(tester, _Text.worksAt);
      await _expectText(tester, 'Istanbul Health Institute');
      await _expectText(tester, 'Istanbul');
      expect(find.text('card.doctorCount'), findsNothing);

      await _expectText(tester, _Text.services);
      await _expectText(tester, 'Skin examination');
      await _expectText(tester, _Text.languages);
      await _expectText(tester, 'Turkish');
      await _expectText(tester, _Text.insurance);
      await _expectText(tester, 'Private insurance');
      await _expectText(tester, _Text.workingHours);
      await _expectText(tester, 'Mon-Fri 09:00-17:00');
      expect(find.text(_Text.book), findsOneWidget);
    });

    testWidgets(
      'renders organization roster as compact doctor cards and departments',
      (tester) async {
        final organization = _richOrganization();

        await _pumpDetail(tester, provider: organization);

        expect(find.text('Hamburg Health Campus'), findsOneWidget);
        await _expectText(tester, _Text.doctors);
        await _expectText(tester, 'Dr. Bruno Klein');
        expect(find.text('Hamburg Health Campus'), findsOneWidget);

        await _expectText(tester, _Text.departments);
        await _expectText(tester, 'category.cardiology');
        await _expectText(tester, 'category.neurology');
        expect(find.text(_Text.book), findsOneWidget);
      },
    );

    testWidgets('hides absent optional sections and shows no-bio fallback', (
      tester,
    ) async {
      const doctor = Doctor(
        id: 'd-minimal',
        name: 'Dr. Minimal',
        country: 'Türkiye',
        city: 'Ankara',
        category: ProviderCategory.generalPractice,
      );

      await _pumpDetail(tester, provider: doctor);

      expect(find.text('Dr. Minimal'), findsOneWidget);
      await _expectText(tester, _Text.about);
      await _expectText(tester, _Text.noBio);
      expect(find.text(_Text.contact), findsNothing);
      expect(find.text(_Text.worksAt), findsNothing);
      expect(find.text(_Text.services), findsNothing);
      expect(find.text(_Text.languages), findsNothing);
      expect(find.text(_Text.insurance), findsNothing);
      expect(find.text(_Text.workingHours), findsNothing);
    });

    testWidgets('not found state shows the no-data empty view', (tester) async {
      await _pumpDetail(tester, initialState: const ProviderDetailNotFound());

      expect(find.text(_Text.emptyNoDataTitle), findsOneWidget);
      expect(find.text(_Text.emptyNoDataMessage), findsOneWidget);
      expect(find.text(_Text.book), findsNothing);
    });

    testWidgets('retry reloads through the cubit and renders success', (
      tester,
    ) async {
      final repository = _FakeProvidersRepository(result: _richDoctor());
      await _pumpDetail(
        tester,
        repository: repository,
        providerId: 'd-ada',
        initialState: const ProviderDetailFailure(NetworkFailure()),
      );

      expect(find.text(_Text.errorNetworkTitle), findsOneWidget);
      await tester.tap(find.text(_Text.retry));
      await tester.pumpAndSettle();

      expect(repository.requestedIds, ['d-ada']);
      expect(find.text('Dr. Ada Yilmaz'), findsOneWidget);
    });
  });
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  HealthcareProvider? provider,
  ProviderDetailState? initialState,
  _FakeProvidersRepository? repository,
  String? providerId,
}) async {
  final resolvedProvider = provider ?? _richDoctor();
  final resolvedRepository =
      repository ?? _FakeProvidersRepository(result: resolvedProvider);
  final resolvedProviderId = providerId ?? resolvedProvider.id;
  final cubit = ProviderDetailCubit(GetProviderById(resolvedRepository));
  addTearDown(cubit.close);

  cubit.debugEmit(initialState ?? ProviderDetailSuccess(resolvedProvider));

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider.value(
        value: cubit,
        child: ProviderDetailPage(providerId: resolvedProviderId),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _expectText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    for (var i = 0; i < 10; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -260));
      await tester.pumpAndSettle();
      if (finder.evaluate().isNotEmpty) break;
    }
  }
  expect(finder, findsAtLeastNWidgets(1));
}

Doctor _richDoctor() {
  return const Doctor(
    id: 'd-ada',
    name: 'Dr. Ada Yilmaz',
    country: 'Türkiye',
    city: 'Istanbul',
    category: ProviderCategory.dermatology,
    rating: 4.8,
    phone: '+90 212 000 00 00',
    email: 'ada@clinic.test',
    website: 'https://ada-clinic.test',
    address: 'Istanbul, Türkiye',
    detailSummary: 'Clear diagnosis and practical follow-up.',
    languages: ['Turkish', 'English'],
    acceptedInsurances: ['Private insurance'],
    workingHours: ['Mon-Fri 09:00-17:00'],
    services: ['Skin examination', 'Acne treatment'],
    organization: ProviderRef(
      id: 'o-istanbul',
      name: 'Istanbul Health Institute',
      kind: ProviderKind.organization,
      orgType: OrganizationType.hospital,
      city: 'Istanbul',
    ),
  );
}

Organization _richOrganization() {
  return const Organization(
    id: 'o-hamburg',
    name: 'Hamburg Health Campus',
    country: 'Germany',
    city: 'Hamburg',
    type: OrganizationType.hospital,
    rating: 4.6,
    detailSummary: 'Multidisciplinary care campus.',
    departments: [ProviderCategory.cardiology, ProviderCategory.neurology],
    doctorIds: ['d-bruno'],
    doctors: [
      ProviderRef(
        id: 'd-bruno',
        name: 'Dr. Bruno Klein',
        kind: ProviderKind.person,
        specialty: ProviderCategory.cardiology,
      ),
    ],
  );
}

class _FakeProvidersRepository implements ProvidersRepository {
  _FakeProvidersRepository({required this.result});

  final HealthcareProvider result;
  final List<String> requestedIds = [];

  @override
  Future<HealthcareProvider> getProviderById(String id) async {
    requestedIds.add(id);
    return result;
  }

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) async {
    return ProviderPage(
      items: [result],
      pagination: PaginationInfo(
        page: page,
        limit: limit,
        total: 1,
        hasMore: false,
      ),
    );
  }
}

abstract final class _Text {
  const _Text._();

  static const retry = 'common.retry';
  static const contact = 'detail.contact';
  static const about = 'detail.about';
  static const noBio = 'detail.noBio';
  static const book = 'detail.book';
  static const services = 'detail.services';
  static const languages = 'detail.languages';
  static const insurance = 'detail.insurance';
  static const workingHours = 'detail.workingHours';
  static const worksAt = 'detail.worksAt';
  static const departments = 'detail.departments';
  static const doctors = 'detail.doctors';
  static const emptyNoDataTitle = 'empty.noData.title';
  static const emptyNoDataMessage = 'empty.noData.message';
  static const errorNetworkTitle = 'error.network.title';
}
