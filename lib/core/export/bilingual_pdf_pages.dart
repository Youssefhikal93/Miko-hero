part of 'story_pdf_service.dart';

/// Characters of one language printed under the picture on one sheet.
///
/// Two panels share a sheet with the picture, so a longer passage continues on
/// a further sheet instead of pushing words off the page.
const _bilingualPassage = 360;

/// Content width of a bilingual sheet, inside its margins.
const _bilingualWidth = 515.0;

/// Room a sheet has for its picture and panels, before the safety fit.
const _bilingualRoom = 640.0;

/// Height the second title adds to the cover, taken from its picture.
const _bilingualCoverRoom = 70.0;

/// The second language of one export: its words, direction and faces.
///
/// Resolved once per build, so each language on a sheet keeps its own text
/// direction, alignment and font rather than inheriting the book's.
class _Bilingual {
  _Bilingual({
    required this.translation,
    required this.display,
    required this.bodyLatin,
    required this.bodyArabic,
  }) : layout = StoryPdfLayout(translation.language);

  /// The reviewed words printed beside the original.
  final StoryTranslation translation;

  /// Direction and mirrored measurements of the second language.
  final StoryPdfLayout layout;

  /// Display face for the second language's title.
  final pw.Font display;

  /// Latin and Arabic body faces, as the book already loaded them.
  final pw.Font bodyLatin;
  final pw.Font bodyArabic;

  /// Body face of the second language's own script.
  pw.Font get body => layout.isRtl ? bodyArabic : bodyLatin;

  /// The other script's face, so a stray word never prints as a blank box.
  pw.Font get bodyFallback => layout.isRtl ? bodyLatin : bodyArabic;
}

/// Pieces of a passage that each fit beside a second passage on one sheet:
/// after a sentence where there is one, otherwise between two words.
List<String> _bilingualPassages(String text) {
  final passages = <String>[];
  var rest = text.trim();
  final sentenceEnd = RegExp(r'[.!?؟…"”»](?=\s)');
  while (rest.length > _bilingualPassage) {
    final head = rest.substring(0, _bilingualPassage);
    final sentence = head.lastIndexOf(sentenceEnd);
    final word = head.lastIndexOf(' ');
    final cut = sentence > 0
        ? sentence + 1
        : word > 0
        ? word
        : _bilingualPassage;
    passages.add(rest.substring(0, cut).trim());
    rest = rest.substring(cut).trim();
  }
  return passages..add(rest);
}

/// Rough height of one panel holding [passage], generous on purpose.
double _bilingualPanelHeight(String passage) =>
    (passage.length / 55).ceil() * 20.0 + 60;

extension _BilingualPages on StoryPdfService {
  /// Loads the faces the second language needs on top of the book's own.
  Future<_Bilingual> _bilingualFor(
    _StoryPdfFonts fonts,
    StoryTranslation translation,
  ) async {
    final isArabic = translation.language == AppLanguage.arabic;
    final display = isArabic == fonts.isArabic
        ? fonts.display
        : pw.Font.ttf(
            await _assetBundle.load(
              isArabic ? _displayArabicAsset : _displayLatinAsset,
            ),
          );
    return _Bilingual(
      translation: translation,
      display: display,
      bodyLatin: fonts.bodyLatin,
      bodyArabic: fonts.bodyArabic,
    );
  }

  /// The translation [options] asks for, or null for a one-language book.
  ///
  /// Throws a [StateError] when it was asked for but is missing, has an empty
  /// page or title, or was not reviewed against the book's present words: a
  /// bilingual book is never printed with a gap or an unchecked page.
  StoryTranslation? _printableTranslation(
    StoryBook story,
    StoryPdfOptions options,
  ) {
    final language = options.secondLanguage;
    if (language == null) return null;
    final entry = story.content.translationFor(language);
    if (entry == null || !story.content.translationReady(entry)) {
      throw StateError('The translation is not reviewed and complete.');
    }
    return entry;
  }

  /// The second title under the first on the cover, in its own direction.
  pw.Widget _bilingualCoverTitle(_Book book) {
    final second = book.bilingual!;
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Directionality(
        textDirection: second.layout.textDirection,
        child: pw.Text(
          second.translation.title,
          textAlign: pw.TextAlign.center,
          textDirection: second.layout.textDirection,
          style: pw.TextStyle(
            font: second.display,
            fontFallback: <pw.Font>[second.body, second.bodyFallback],
            fontSize: 22,
            color: book.palette.ink,
            lineSpacing: 3,
          ),
        ),
      ),
    );
  }

  /// Adds the sheets of one page: both languages under one picture.
  ///
  /// The picture opens the first sheet and takes whatever room the two
  /// passages leave. A passage too long for that room continues on further
  /// sheets, each carrying the next piece of both languages, and a sheet is
  /// scaled down as a last resort, so unequal paragraphs never print off the
  /// page or fail the export.
  void _addBilingualPage(
    pw.Document document,
    _Book book,
    StoryPage page,
    pw.MemoryImage? illustration,
  ) {
    final second = book.bilingual!;
    final first = _bilingualPassages(page.text);
    final other = _bilingualPassages(
      second.translation.pages[book.story.content.pages.indexOf(page)],
    );
    final sheets = math.max(first.length, other.length);
    for (var sheet = 0; sheet < sheets; sheet++) {
      final originalWords = sheet < first.length ? first[sheet] : null;
      final secondWords = sheet < other.length ? other[sheet] : null;
      final panels =
          (originalWords == null ? 0 : _bilingualPanelHeight(originalWords)) +
          (secondWords == null ? 0 : _bilingualPanelHeight(secondWords));
      final picture = sheet == 0 ? illustration : null;
      final pictureHeight = picture == null
          ? 0.0
          : math.min(
              _bilingualWidth *
                  (picture.height ?? 1).toDouble() /
                  (picture.width ?? 1).toDouble(),
              math.max(120.0, _bilingualRoom - panels - 34),
            );
      document.addPage(
        pw.Page(
          pageTheme: _pageTheme(
            book,
            margin: const pw.EdgeInsets.fromLTRB(40, 44, 40, 44),
          ),
          build: (context) => pw.Column(
            children: <pw.Widget>[
              pw.Expanded(
                child: pw.FittedBox(
                  fit: pw.BoxFit.scaleDown,
                  alignment: pw.Alignment.topCenter,
                  child: pw.SizedBox(
                    width: _bilingualWidth,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: <pw.Widget>[
                        _pageBadge(book, page),
                        if (picture != null) ...<pw.Widget>[
                          _framedPicture(book, picture, height: pictureHeight),
                          pw.SizedBox(height: 22),
                        ],
                        if (originalWords != null)
                          _bilingualPanel(
                            book,
                            layout: book.layout,
                            font: book.fonts.body,
                            fallback: book.fonts.bodyFallback,
                            passage: originalWords,
                          ),
                        if (originalWords != null && secondWords != null)
                          pw.SizedBox(height: 12),
                        if (secondWords != null)
                          _bilingualPanel(
                            book,
                            layout: second.layout,
                            font: second.body,
                            fallback: second.bodyFallback,
                            passage: secondWords,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              _footer(book, context),
            ],
          ),
        ),
      );
    }
  }

  /// One language's prose panel, with that language's own direction, side
  /// for the accent bar and inner padding, and font.
  pw.Widget _bilingualPanel(
    _Book book, {
    required StoryPdfLayout layout,
    required pw.Font font,
    required pw.Font fallback,
    required String passage,
  }) {
    return pw.Directionality(
      textDirection: layout.textDirection,
      child: pw.Container(
        width: double.infinity,
        padding: layout.prosePanelInsets,
        decoration: pw.BoxDecoration(
          color: book.palette.panel,
          borderRadius: pw.BorderRadius.circular(_corner),
          border: pw.Border.all(color: book.palette.soft, width: 1),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: <pw.Widget>[
            pw.Container(
              alignment: layout.accentBarAlignment,
              child: pw.Container(
                width: 48,
                height: 3,
                decoration: pw.BoxDecoration(
                  color: book.palette.accent,
                  borderRadius: pw.BorderRadius.circular(2),
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              passage,
              textAlign: pw.TextAlign.start,
              textDirection: layout.textDirection,
              style: pw.TextStyle(
                font: font,
                fontFallback: <pw.Font>[fallback],
                fontSize: 13,
                lineSpacing: 4,
                color: book.palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
