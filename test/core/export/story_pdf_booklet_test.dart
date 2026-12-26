import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/story_pdf_booklet.dart';

/// The physical order of a folded booklet, as pure arithmetic.
void main() {
  for (final rtl in <bool>[false, true]) {
    final direction = rtl ? 'right to left' : 'left to right';
    group('a $direction booklet', () {
      for (var pages = 1; pages <= 16; pages++) {
        test('of $pages pages is padded to whole sheets and reads in order', () {
          final plan = BookletPlan(pages, rtl: rtl);

          expect(plan.paddedCount % 4, 0);
          expect(plan.paddedCount - pages, lessThan(4));
          expect(plan.blankCount, plan.paddedCount - pages);
          expect(plan.faces, hasLength(plan.sheetCount * 2));

          final seen = <int>[
            for (final face in plan.faces) ...<int>[face.left, face.right],
          ]..sort();
          expect(seen, <int>[for (var i = 0; i < plan.paddedCount; i++) i]);

          final last = plan.paddedCount - 1;
          for (var sheet = 0; sheet < plan.sheetCount; sheet++) {
            final front = plan.faces[sheet * 2];
            final back = plan.faces[sheet * 2 + 1];
            // The front of the outermost sheet shows the front cover on the
            // side a book of this direction starts from, and the back cover on
            // the other.
            if (sheet == 0) {
              expect(rtl ? front.left : front.right, 0);
              expect(rtl ? front.right : front.left, last);
            }
            // Turning the sheet over swaps the halves: what is behind the left
            // half is the right half of the back. Each half is a leaf whose two
            // sides are neighbouring pages, an even page then the odd one.
            final leaves = <(int, int)>[
              (front.left, back.right),
              (front.right, back.left),
            ];
            for (final (a, b) in leaves) {
              final low = a < b ? a : b;
              expect(low.isEven, isTrue, reason: 'leaf $a/$b');
              expect((a - b).abs(), 1, reason: 'leaf $a/$b');
            }
            // Sheet k holds leaf 2k/2k+1 at the front of the book and the
            // matching leaf at the back, so folding nests the sheets in order.
            expect(
              <int>{front.left, front.right, back.left, back.right},
              <int>{
                2 * sheet,
                2 * sheet + 1,
                last - 2 * sheet,
                last - 1 - 2 * sheet,
              },
            );
          }
        });
      }
    });
  }

  test('an eight page book prints the way a stapled booklet is stacked', () {
    final ltr = BookletPlan(8, rtl: false).faces.map((f) => '$f').toList();
    final rtl = BookletPlan(8, rtl: true).faces.map((f) => '$f').toList();

    expect(ltr, <String>['7|0', '1|6', '5|2', '3|4']);
    expect(rtl, <String>['0|7', '6|1', '2|5', '4|3']);
  });

  test('the fold lies on the inner edge of every page', () {
    final plan = BookletPlan(8, rtl: false);

    expect(plan.spineOf(0), BookletSpine.left);
    expect(plan.spineOf(7), BookletSpine.right);
    expect(BookletPlan(8, rtl: true).spineOf(0), BookletSpine.right);
    expect(plan.spineOf(99), BookletSpine.none);
  });

  test('an empty book needs no sheets', () {
    expect(BookletPlan(0, rtl: false).faces, isEmpty);
  });
}
