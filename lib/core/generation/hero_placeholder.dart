/// The word the Worker receives in place of the child's name.
const heroPlaceholder = 'HERO';

/// Short Arabic words written joined to the front of a name: "and", "so",
/// "for", "with", "like".
const _joinedArabic = '[\u0648\u0641\u0628\u0644\u0643]{0,2}';

/// [value] with every name in [names] replaced by [heroPlaceholder].
///
/// Only whole names are replaced, in any letter case, so a short name leaves
/// the ordinary words around it alone: "Ali" stays out of "alien", and the
/// Arabic for "Ali" out of the everyday word for "on him". An Arabic name is
/// still found when it carries vowel marks or a joined short word such as
/// "and", and a Latin one when it has a possessive "s". Longest name first, so
/// a short one never leaves half of a longer one behind.
String namelessText(String value, Iterable<String> names) {
  final ordered = <String>{
    for (final name in names)
      if (name.trim().isNotEmpty) name.trim(),
  }.toList()..sort((a, b) => b.length.compareTo(a.length));
  return ordered.fold(value, (text, name) {
    final letters = name.runes
        .map((rune) => RegExp.escape(String.fromCharCode(rune)))
        .join(r'\p{M}*');
    return text.replaceAllMapped(
      RegExp(
        '(?<!\\p{L})($_joinedArabic)$letters(?=s?(?!\\p{L}))',
        caseSensitive: false,
        unicode: true,
      ),
      (match) => '${match[1]}$heroPlaceholder',
    );
  });
}
