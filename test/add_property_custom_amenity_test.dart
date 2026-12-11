import 'package:admin_mobile_app/core/constants/api_constants.dart';
import 'package:admin_mobile_app/core/network/api_client.dart';
import 'package:admin_mobile_app/data/repositories/property_repository.dart';
import 'package:admin_mobile_app/presentation/blocs/property/property_bloc.dart';
import 'package:admin_mobile_app/presentation/blocs/settings/settings_bloc.dart';
import 'package:admin_mobile_app/presentation/pages/properties/add_property_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('custom amenity entry survives keyboard resize and saves',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final settingsBloc = SettingsBloc();
    final propertyBloc = PropertyBloc(
      PropertyRepository(
        ApiClient(
          baseUrl: ApiConstants.baseUrl,
          navigatorKey: GlobalKey<NavigatorState>(),
        ),
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await settingsBloc.close();
      await propertyBloc.close();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settingsBloc),
          BlocProvider.value(value: propertyBloc),
        ],
        child: const MaterialApp(home: AddPropertyPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Custom'));
    await tester.pumpAndSettle();

    final amenityField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText ==
              'e.g. Sauna, Squash Court, Rooftop Deck',
    );
    await tester.tap(amenityField);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    await tester.enterText(amenityField, 'Rooftop Deck');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();

    expect(find.text('Rooftop Deck'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
