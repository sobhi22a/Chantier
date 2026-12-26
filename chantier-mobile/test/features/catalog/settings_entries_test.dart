import 'package:bloc_test/bloc_test.dart';
import 'package:chantier_mobile/core/l10n/locale_cubit.dart';
import 'package:chantier_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:chantier_mobile/features/settings/presentation/settings_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_app.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  Future<void> pumpSettings(
    WidgetTester tester,
    List<String> permissions,
    List<String> opened,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final locale = LocaleCubit(await SharedPreferences.getInstance());
    addTearDown(locale.close);
    final auth = _MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState.authenticated(testUser(permissions: permissions)),
    );
    await tester.pumpWidget(
      testApp(
        home: SettingsScreen(
          authRepository: FakeAuthRepository(),
          onLogout: () {},
          onOpenProducts: () => opened.add('products'),
          onOpenSuppliers: () => opened.add('suppliers'),
        ),
        wrap: (app) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<LocaleCubit>.value(value: locale),
          ],
          child: app,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('catalogue propose selon les droits de lecture', (tester) async {
    final opened = <String>[];
    await pumpSettings(tester, const [
      'Products.View',
      'Suppliers.View',
    ], opened);
    await tester.tap(find.text('Produits'));
    await tester.tap(find.text('Fournisseurs'));
    expect(opened, ['products', 'suppliers']);
  });

  testWidgets('sans droit : aucune entree', (tester) async {
    await pumpSettings(tester, const ['Sites.View'], []);
    expect(find.text('Produits'), findsNothing);
    expect(find.text('Fournisseurs'), findsNothing);
  });
}
