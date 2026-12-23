import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/generation/hero_placeholder.dart';

void main() {
  test('a name is replaced as a whole word only, in any case', () {
    expect(
      namelessText('Ali met an alien. ALI and Alis hat, Ali\'s cat.', ['Ali']),
      'HERO met an alien. HERO and HEROs hat, HERO\'s cat.',
    );
  });

  test('an Arabic name is found with joined words and vowel marks', () {
    expect(
      namelessText('ذهب علي وعلي إليه، وسلّم عليه. قال عَلِيّ: لعلي!', ['علي']),
      'ذهب HERO وHERO إليه، وسلّم عليه. قال HEROّ: لHERO!',
    );
  });

  test('the longest name wins and blanks are ignored', () {
    expect(
      namelessText('Anna-Mia and Mia', ['Mia', '', 'Anna-Mia']),
      'HERO and HERO',
    );
  });
}
