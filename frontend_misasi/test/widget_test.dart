import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend_misasi/main.dart';
import 'package:frontend_misasi/features/auth/models/auth_models.dart';
import 'package:frontend_misasi/features/auth/pages/role_router_page.dart';
import 'package:frontend_misasi/features/auth/services/auth_service.dart';
import 'package:frontend_misasi/shared/app_localizations.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthService().clearSession();
    appLocale.value = const Locale('en');
  });

  testWidgets('onboarding opens the public home and mini apps', (tester) async {
    await tester.pumpWidget(const MisasiApp());

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ready for\nMG2021?'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Tafadhali ingia kwanza'), findsNothing);

    await tester.tap(find.text('See All →'));
    await tester.pumpAndSettle();
    expect(find.text('More Services'), findsOneWidget);
    expect(find.text('Election System'), findsOneWidget);
    expect(find.text('My Contributions'), findsOneWidget);
    expect(find.text('All Leaders'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mini Apps').first);
    await tester.pumpAndSettle();
    expect(find.text('Mini Apps'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.tap(find.text('Events').last);
    await tester.pumpAndSettle();
    expect(find.text('Email or Phone Number'), findsOneWidget);
    expect(find.text('Ready for\nMG2021?'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('Ready for\nMG2021?'), findsOneWidget);
  });

  testWidgets('role router opens the correct shell', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RoleRouterPage(
          user: AuthUser(id: 'member', name: 'Member', role: UserRole.member),
        ),
      ),
    );
    expect(find.text('Home'), findsWidgets);

    await tester.pumpWidget(
      const MaterialApp(
        home: RoleRouterPage(
          user: AuthUser(
            id: 'accountant',
            name: 'Accountant',
            role: UserRole.accountant,
          ),
        ),
      ),
    );
    expect(find.text('Leadership Dashboard'), findsWidgets);

    await tester.pumpWidget(
      const MaterialApp(
        home: RoleRouterPage(
          user: AuthUser(
            id: 'chair',
            name: 'Chair',
            role: UserRole.chairperson,
          ),
        ),
      ),
    );
    expect(find.text('Leadership Dashboard'), findsWidgets);
  });

  testWidgets('Swahili keeps Material actions available', (tester) async {
    appLocale.value = const Locale('sw');
    await tester.pumpWidget(const MisasiApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Endelea'), findsOneWidget);
    await tester.tap(find.text('Endelea'));
    await tester.pumpAndSettle();
    expect(find.text('Karibu tena'), findsOneWidget);
    expect(find.text('Ingia'), findsNothing);

    appLocale.value = const Locale('en');
  });
}
