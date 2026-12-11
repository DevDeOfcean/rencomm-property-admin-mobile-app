import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_mobile_app/presentation/widgets/amenity_icon_picker.dart';

void main() {
  testWidgets('returns a selected built-in icon identifier', (tester) async {
    String? selectedIcon;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              selectedIcon = await AmenityIconPicker.show(context);
            },
            child: const Text('Open icon picker'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open icon picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('wifi'));
    await tester.pumpAndSettle();

    expect(selectedIcon, 'wifi');
  });

  testWidgets('allows leaving a custom amenity without an icon',
      (tester) async {
    String? selectedIcon = 'wifi';
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              selectedIcon = await AmenityIconPicker.show(
                context,
                selectedIcon: selectedIcon,
              );
            },
            child: const Text('Open icon picker'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open icon picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No icon'));
    await tester.pumpAndSettle();

    expect(selectedIcon, '');
  });
}
