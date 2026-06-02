import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/features/providers/presentation/models/doctor_card_model.dart';
import 'package:medifinder/features/providers/presentation/models/organization_card_model.dart';
import 'package:medifinder/features/providers/presentation/widgets/doctor_card.dart';
import 'package:medifinder/features/providers/presentation/widgets/organization_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  testWidgets(
    'provider cards render and hide optional rows from their models',
    (tester) async {
      await _pumpCard(
        tester,
        DoctorCard(
          model: const DoctorCardModel(
            id: 'd01',
            name: 'Dr. Ada',
            category: ProviderCategory.dermatology,
            rating: 4.8,
            location: 'Istanbul, Türkiye',
            organizationName: 'Istanbul Hospital',
          ),
        ),
      );

      expect(find.text('Dr. Ada'), findsOneWidget);
      expect(find.text('Istanbul, Türkiye'), findsOneWidget);
      expect(find.text('Istanbul Hospital'), findsOneWidget);
      expect(find.text('Dermatology'), findsOneWidget);

      await _pumpCard(
        tester,
        DoctorCard(
          model: const DoctorCardModel(
            id: 'd02',
            name: 'Dr. Compact',
            category: ProviderCategory.generalPractice,
          ),
        ),
      );

      expect(find.text('Dr. Compact'), findsOneWidget);
      expect(find.text('Istanbul, Türkiye'), findsNothing);
      expect(find.text('Istanbul Hospital'), findsNothing);
      expect(find.text('General Practice'), findsOneWidget);

      await _pumpCard(
        tester,
        OrganizationCard(
          model: const OrganizationCardModel(
            id: 'o01',
            name: 'Istanbul Health Institute',
            type: OrganizationType.hospital,
            rating: 4.6,
            location: 'Istanbul, Türkiye',
            departments: [ProviderCategory.cardiology],
            doctorCount: 3,
          ),
        ),
      );

      expect(find.text('Istanbul Health Institute'), findsOneWidget);
      expect(find.text('Hospital'), findsOneWidget);
      expect(find.text('Istanbul, Türkiye'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
      expect(find.text('3 doctors'), findsOneWidget);

      await _pumpCard(
        tester,
        OrganizationCard(
          model: const OrganizationCardModel(
            id: 'o02',
            name: 'Compact Clinic',
            type: OrganizationType.clinic,
          ),
        ),
      );

      expect(find.text('Compact Clinic'), findsOneWidget);
      expect(find.text('Clinic'), findsOneWidget);
      expect(find.text('Istanbul, Türkiye'), findsNothing);
      expect(find.text('Cardiology'), findsNothing);
      expect(find.text('3 doctors'), findsNothing);
    },
  );
}

Future<void> _pumpCard(WidgetTester tester, Widget child) async {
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
      child: _CardTestApp(child: child),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

class _CardTestApp extends StatelessWidget {
  const _CardTestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(child: SizedBox(width: 360, child: child)),
      ),
    );
  }
}
