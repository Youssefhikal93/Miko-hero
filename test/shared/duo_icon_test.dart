import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/shared/duo_icon.dart';

/// The navigation shapes, whose outlines are parsed only when first painted.
void main() {
  testWidgets('every destination draws at the size it was asked for', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: <Widget>[
            for (final icon in AppDuoIcon.values) DuoIcon(icon, size: 36),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final icons = find.byType(DuoIcon);
    expect(icons, findsNWidgets(AppDuoIcon.values.length));
    expect(tester.getSize(icons.first), const Size.square(36));
  });
}
