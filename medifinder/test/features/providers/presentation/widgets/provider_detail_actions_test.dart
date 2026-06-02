import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_ref.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_book_bar.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_pick_doctor_sheet.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_rate_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  testWidgets('provider detail action widgets return values and callbacks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    int? rating;
    ProviderRef? pickedDoctor;
    var bookCalls = 0;

    await _pumpActions(
      tester,
      onRating: (value) => rating = value,
      onDoctorPicked: (value) => pickedDoctor = value,
      onBook: () => bookCalls++,
    );

    await tester.tap(find.text('open-rate'));
    await _pumpUntilFound(tester, find.text('Rate this provider'));
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Submit rating'));
    await tester.pumpAndSettle();
    expect(rating, 4);

    await tester.tap(find.text('open-pick'));
    await _pumpUntilFound(tester, find.text('Pick a doctor to book'));
    await tester.tap(find.text('Dr. Roster'));
    await tester.pumpAndSettle();
    expect(pickedDoctor?.id, 'd-roster');

    await tester.tap(find.text('Book appointment'));
    await tester.pump();
    expect(bookCalls, 1);
  });
}

Future<void> _pumpActions(
  WidgetTester tester, {
  required ValueChanged<int> onRating,
  required ValueChanged<ProviderRef> onDoctorPicked,
  required VoidCallback onBook,
}) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.translationsPath,
      fallbackLocale: AppLocales.fallback,
      startLocale: AppLocales.english,
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      child: _ActionsTestApp(
        onRating: onRating,
        onDoctorPicked: onDoctorPicked,
        onBook: onBook,
      ),
    ),
  );
  await _pumpUntilFound(tester, find.text('open-rate'));
}

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

Doctor _doctor() {
  return const Doctor(
    id: 'd-action',
    name: 'Dr. Action',
    country: 'Türkiye',
    city: 'Istanbul',
    category: ProviderCategory.dermatology,
  );
}

const _doctorRef = ProviderRef(
  id: 'd-roster',
  name: 'Dr. Roster',
  kind: ProviderKind.person,
  specialty: ProviderCategory.cardiology,
);

class _ActionsTestApp extends StatelessWidget {
  const _ActionsTestApp({
    required this.onRating,
    required this.onDoctorPicked,
    required this.onBook,
  });

  final ValueChanged<int> onRating;
  final ValueChanged<ProviderRef> onDoctorPicked;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: _ActionButtons(
            onRating: onRating,
            onDoctorPicked: onDoctorPicked,
          ),
        ),
        bottomNavigationBar: ProviderBookBar(onBook: onBook),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.onRating, required this.onDoctorPicked});

  final ValueChanged<int> onRating;
  final ValueChanged<ProviderRef> onDoctorPicked;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () async {
            final result = await Navigator.of(context).push<int>(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  body: Center(child: ProviderRateSheet(provider: _doctor())),
                ),
              ),
            );
            if (result != null) onRating(result);
          },
          child: const Text('open-rate'),
        ),
        TextButton(
          onPressed: () async {
            final result = await Navigator.of(context).push<ProviderRef>(
              MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(
                    child: ProviderPickDoctorSheet(doctors: [_doctorRef]),
                  ),
                ),
              ),
            );
            if (result != null) onDoctorPicked(result);
          },
          child: const Text('open-pick'),
        ),
      ],
    );
  }
}
