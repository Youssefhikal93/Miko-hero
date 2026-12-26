import 'dart:math' as math;

import 'package:miko_hero/core/export/pdf_book_text.dart';
import 'package:miko_hero/core/export/pdf_lesson_words.dart';
import 'package:miko_hero/core/export/story_pdf_booklet.dart';
import 'package:miko_hero/core/export/story_pdf_geometry.dart';
import 'package:miko_hero/core/export/story_pdf_layout.dart';
import 'package:miko_hero/core/export/story_pdf_look.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_pictures.dart';
import 'package:miko_hero/core/export/story_pdf_symbols.dart';
import 'package:miko_hero/core/export/story_pdf_text_fit.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _brandName = 'Iam Hero';

/// The faces a book is printed in, already loaded.
class PdfBookFonts {
  /// Creates the set.
  const PdfBookFonts({
    required this.wordmark,
    required this.body,
    required this.bodyFallback,
    required this.display,
  });

  /// The app mark's face.
  final pw.Font wordmark;

  /// Body face of the story's own script.
  final pw.Font body;

  /// Body face of the other script, kept as a fallback.
  final pw.Font bodyFallback;

  /// Headline face.
  final pw.Font display;

  /// Fallbacks for headline text, so a title never prints a blank box.
  List<pw.Font> get fallbacks => <pw.Font>[body, bodyFallback];
}

/// One page of the book, ready to be set on its own sheet or two to a sheet.
class PdfLogicalPage {
  /// Creates a page of [geometry] drawn by [build].
  const PdfLogicalPage({required this.geometry, required this.build});

  /// A page with nothing on it, used as booklet padding.
  PdfLogicalPage.blank(PdfPageGeometry geometry)
    : this(geometry: geometry, build: (_, _) => pw.SizedBox.shrink());

  /// The size the page prints at.
  final PdfPageGeometry geometry;

  /// Draws the page, given the side of it that is folded and its number.
  final pw.Widget Function(BookletSpine spine, int number) build;
}

/// Builds every part of a book for any layout, paper size and text size, as
/// fixed-size pages.
///
/// Pages are fixed rather than flowing so that a booklet can place any two of
/// them side by side. Prose that does not fit one page is measured and either
/// shrinks within limits or continues on a further page here, before drawing,
/// and a last safety net scales a part down instead of ever clipping it.
class PdfPageKit {
  /// Creates a kit for one book.
  PdfPageKit({
    required this.story,
    required this.options,
    required this.fonts,
    required this.text,
    required this.layout,
    required StoryPdfPalette palette,
    required this.createdOn,
    required PdfTextMeasure measure,
    required double lineHeight,
    this.kingdomSymbol,
  }) : look = PdfLook.of(options.layout, palette),
       portrait = PdfPageGeometry.forPaper(options.paper),
       fitter = ProseFitter(measure: measure, lineHeight: lineHeight),
       _lineHeight = lineHeight;

  /// The story being printed.
  final StoryBook story;

  /// The parent's choices for this export.
  final StoryPdfOptions options;

  /// The fonts.
  final PdfBookFonts fonts;

  /// Strings in the story's language.
  final AppLocalizations text;

  /// Reading direction.
  final StoryPdfLayout layout;

  /// The creation date, already written out.
  final String createdOn;

  /// The child's chosen badge, when there is one.
  final KingdomSymbol? kingdomSymbol;

  /// Colours and line weights.
  final PdfLook look;

  /// The upright page of the chosen paper.
  final PdfPageGeometry portrait;

  /// Measures prose.
  final ProseFitter fitter;

  final double _lineHeight;

  bool get _booklet => options.printsBooklet;
  bool get _sideways => options.layout == PdfLayoutStyle.landscapeSpread;

  /// The page story pages and the cover print on.
  PdfPageGeometry get _storyGeometry => _sideways ? portrait.turned : portrait;

  /// Spacing unit that follows the page size.
  double _k(PdfPageGeometry g) => math.min(g.width, g.height) / 595.28;

  /// Body type size, in points, for [g]: page, text size and layout together.
  double _body(PdfPageGeometry g, double base) =>
      base * g.typeScale * textSizeFactor(options.textSize) * look.typeBoost;

  /// Width of the area content may use on [g].
  double _contentWidth(PdfPageGeometry g) =>
      g.width - 2 * g.margin - (_booklet ? g.bindingInset : 0);

  double _contentHeight(PdfPageGeometry g) => g.height - 2 * g.margin;

  /// Sets [child] on a page, leaving room at the fold of a booklet.
  pw.Widget _framed(
    PdfPageGeometry g,
    BookletSpine spine,
    pw.Widget child, {
    bool bleed = false,
  }) {
    final inset = _booklet ? g.bindingInset : 0.0;
    final m = bleed ? 0.0 : g.margin;
    return pw.Directionality(
      textDirection: layout.textDirection,
      child: pw.Container(
        width: g.width,
        height: g.height,
        color: look.palette.wash,
        padding: pw.EdgeInsets.fromLTRB(
          m + (spine == BookletSpine.left ? inset : 0),
          m,
          m + (spine == BookletSpine.right ? inset : 0),
          m,
        ),
        child: child,
      ),
    );
  }

  PdfLogicalPage _page(
    PdfPageGeometry g,
    pw.Widget Function(int number) content, {
    bool bleed = false,
  }) {
    return PdfLogicalPage(
      geometry: g,
      build: (spine, number) =>
          _framed(g, spine, content(number), bleed: bleed),
    );
  }

  // ---------------------------------------------------------------- parts ---

  /// The cover: the opening picture, the title and the hero.
  PdfLogicalPage cover(pw.MemoryImage? picture, pw.MemoryImage? photo) {
    final g = _storyGeometry;
    final k = _k(g);
    final w = _contentWidth(g);
    final h = _contentHeight(g);
    final titleSize = 32 * g.typeScale * look.typeBoost;
    pw.Widget title() => PdfBookText(
      story.content.title,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        font: fonts.display,
        fontFallback: fonts.fallbacks,
        fontSize: titleSize,
        color: look.palette.ink,
        lineSpacing: 3,
      ),
    );
    pw.Widget hero() => options.showHeroOnCover
        ? pw.Padding(
            padding: pw.EdgeInsets.only(top: 12 * k),
            child: PdfBookText(
              text.pdfForHero(story.content.request.heroName),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: 15 * g.typeScale,
                color: look.palette.accent,
              ),
            ),
          )
        : pw.SizedBox.shrink();
    pw.Widget portraitPhoto() => photo == null
        ? pw.SizedBox.shrink()
        : pw.Padding(
            padding: pw.EdgeInsets.only(top: 18 * k),
            child: pw.Container(
              width: 110 * k,
              height: 110 * k,
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(look.corner),
                border: pw.Border.all(color: look.palette.accent, width: 3),
                image: pw.DecorationImage(image: photo),
              ),
            ),
          );

    if (_sideways) {
      final pictureWidth = w * 0.54;
      final side = _picture(picture, pictureWidth, h, ornament: true);
      final words = pw.Expanded(
        child: pw.Center(
          child: _fit(
            pw.SizedBox(
              width: w - pictureWidth - 28 * k,
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: <pw.Widget>[
                  _brandMark(size: 30 * k),
                  pw.SizedBox(height: 24 * k),
                  title(),
                  hero(),
                  portraitPhoto(),
                ],
              ),
            ),
          ),
        ),
      );
      return _page(
        g,
        (_) => pw.Row(
          children: <pw.Widget>[
            side,
            pw.SizedBox(width: 28 * k),
            words,
          ],
        ),
      );
    }

    if (options.layout == PdfLayoutStyle.fullArt && picture != null) {
      // The picture fills the sheet; the title sits on a panel over its foot.
      final panelWidth = w;
      return PdfLogicalPage(
        geometry: g,
        build: (spine, number) {
          final inset = _booklet ? g.bindingInset : 0.0;
          return pw.Directionality(
            textDirection: layout.textDirection,
            child: pw.Container(
              width: g.width,
              height: g.height,
              color: look.palette.wash,
              child: pw.Stack(
                children: <pw.Widget>[
                  pw.Positioned.fill(
                    child: _picture(picture, g.width, g.height, bleed: true),
                  ),
                  pw.Positioned(
                    left: g.margin + (spine == BookletSpine.left ? inset : 0),
                    right: g.margin + (spine == BookletSpine.right ? inset : 0),
                    top: g.margin,
                    child: pw.Align(
                      alignment: pw.Alignment.topCenter,
                      child: _brandPlate(g),
                    ),
                  ),
                  pw.Positioned(
                    left: g.margin + (spine == BookletSpine.left ? inset : 0),
                    right: g.margin + (spine == BookletSpine.right ? inset : 0),
                    bottom: g.margin,
                    child: _panelBox(
                      g,
                      width: panelWidth,
                      child: _fit(
                        pw.SizedBox(
                          width: panelWidth - 2 * 24 * k,
                          child: pw.Column(
                            mainAxisSize: pw.MainAxisSize.min,
                            children: <pw.Widget>[
                              title(),
                              hero(),
                              portraitPhoto(),
                            ],
                          ),
                        ),
                      ),
                      pad: 24 * k,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    final photoRoom = photo == null ? 0.0 : 130 * k;
    final pictureHeight = math.max(
      h * 0.25,
      math.min(h * 0.58, h - 190 * k - photoRoom),
    );
    return _page(
      g,
      (_) => _fit(
        pw.SizedBox(
          width: w,
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: <pw.Widget>[
              _brandMark(size: 34 * k),
              pw.SizedBox(height: 10 * k),
              _picture(picture, w, pictureHeight, ornament: true),
              pw.SizedBox(height: 28 * k),
              title(),
              hero(),
              portraitPhoto(),
            ],
          ),
        ),
      ),
    );
  }

  /// The dedication page that names the book's owner.
  PdfLogicalPage dedication() {
    final g = _storyGeometry;
    final k = _k(g);
    final message = options.printableDedication;
    final symbol = kingdomSymbol;
    final length = message.runes.length;
    final messageSize =
        (length <= 80
            ? 15.0
            : length <= 160
            ? 13.0
            : 11.5) *
        g.typeScale;
    final cardWidth = _contentWidth(g);
    return _page(
      g,
      (_) => pw.Center(
        child: _fit(
          pw.SizedBox(
            width: cardWidth,
            child: _card(
              g,
              pad: 34 * k,
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: <pw.Widget>[
                  if (symbol != null) ...<pw.Widget>[
                    _symbol(symbol, 30 * k, look.palette.accent),
                    pw.SizedBox(height: 22 * k),
                  ],
                  _display(
                    text.pdfBelongsTo(story.content.request.heroName),
                    22 * g.typeScale * look.typeBoost,
                  ),
                  pw.SizedBox(height: 18 * k),
                  _rule(70 * k),
                  pw.SizedBox(height: 18 * k),
                  PdfBookText(
                    pdfMoral(story, text),
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      fontSize: 13 * g.typeScale * look.typeBoost,
                      color: look.palette.accent,
                      lineSpacing: 5,
                    ),
                  ),
                  if (message.isNotEmpty) ...<pw.Widget>[
                    pw.SizedBox(height: 22 * k),
                    // A message written in Latin letters keeps its own reading
                    // direction on a right-to-left page.
                    pw.Directionality(
                      textDirection: _hasRtlLetters(message)
                          ? layout.textDirection
                          : pw.TextDirection.ltr,
                      child: PdfBookText(
                        message,
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: messageSize * look.typeBoost,
                          lineSpacing: 5,
                          color: look.palette.ink,
                        ),
                      ),
                    ),
                  ],
                  if (options.showDate) ...<pw.Widget>[
                    pw.SizedBox(height: 26 * k),
                    PdfBookText(
                      text.pdfMadeOn(createdOn),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 10 * g.typeScale,
                        color: look.palette.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static bool _hasRtlLetters(String value) =>
      RegExp(r'[\u0590-\u08FF]').hasMatch(value);

  /// One story page, or several when the prose is too long for one.
  List<PdfLogicalPage> storyPages(StoryPage page, pw.MemoryImage? picture) {
    final g = _storyGeometry;
    if (_sideways) return _sidewaysPages(g, page, picture);
    if (options.layout == PdfLayoutStyle.fullArt && picture != null) {
      return _fullArtPages(g, page, picture);
    }
    return _stackedPages(g, page, picture);
  }

  double get _lineStep => _lineHeight;

  pw.TextStyle _proseStyle(double size) => pw.TextStyle(
    fontSize: size,
    lineSpacing: size * 0.3,
    color: look.palette.ink,
  );

  /// The usual page: badge, picture over words, footer.
  List<PdfLogicalPage> _stackedPages(
    PdfPageGeometry g,
    StoryPage page,
    pw.MemoryImage? picture,
  ) {
    final k = _k(g);
    final w = _contentWidth(g);
    final h = _contentHeight(g);
    final badgeH = _badgeHeight(g);
    final footerH = _footerHeight(g);
    final bodyH = h - badgeH - footerH;
    final gap = 18 * k;
    final padH = 22 * k;
    final padV = 18 * k;
    final barH = 3 * k + 16 * k;
    final titleH = 19 * g.typeScale * _lineStep + 14 * k;
    final textWidth = w - 2 * padH - 6 * k;
    final base = _body(g, 15.5);
    final minimum = math.max(9.0, base * 0.78);
    final follow = bodyH - 2 * padV - barH;

    var pictureHeight = 0.0;
    ProseFit? fit;
    if (picture != null) {
      final natural =
          w *
          (picture.height ?? 1).toDouble() /
          math.max(1, (picture.width ?? 1).toDouble());
      for (final share in <double>[
        look.pictureShare,
        look.pictureShare * 0.8,
        look.pictureShare * 0.62,
      ]) {
        pictureHeight = natural.clamp(
          math.min(bodyH * 0.35, bodyH * share),
          bodyH * share,
        );
        final available = bodyH - pictureHeight - gap - 2 * padV - barH;
        fit = fitter.fit(
          page.text,
          width: textWidth,
          height: follow,
          firstHeight: available,
          maxFontSize: base,
          minFontSize: minimum,
        );
        if (fit.passages.length == 1) break;
      }
    } else {
      fit = fitter.fit(
        page.text,
        width: textWidth,
        height: follow,
        firstHeight: follow - titleH,
        maxFontSize: base,
        minFontSize: minimum,
      );
    }
    final result = fit!;
    final pages = <PdfLogicalPage>[];
    for (final (index, passage) in result.passages.indexed) {
      final withPicture = index == 0 && picture != null;
      pages.add(
        _page(g, (number) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              _badge(g, page),
              if (withPicture) ...<pw.Widget>[
                _picture(picture, w, pictureHeight),
                pw.SizedBox(height: gap),
              ],
              pw.Expanded(
                child: _prosePanel(
                  g,
                  width: w,
                  fontSize: result.fontSize,
                  passage: passage,
                  titled: index == 0 && picture == null,
                ),
              ),
              _footer(g, number),
            ],
          );
        }),
      );
    }
    return pages;
  }

  /// Picture across the whole page, words on a panel over its foot.
  List<PdfLogicalPage> _fullArtPages(
    PdfPageGeometry g,
    StoryPage page,
    pw.MemoryImage picture,
  ) {
    final k = _k(g);
    final w = _contentWidth(g);
    final h = _contentHeight(g);
    final padH = 22 * k;
    final padV = 16 * k;
    final textWidth = w - 2 * padH - 6 * k;
    final base = _body(g, 15.5);
    final minimum = math.max(9.0, base * 0.78);
    final panelMax = h * 0.36;
    final firstText = panelMax - 2 * padV - 12 * k;
    final followText =
        h - _badgeHeight(g) - _footerHeight(g) - 2 * padV - 19 * k;
    final fit = fitter.fit(
      page.text,
      width: textWidth,
      height: followText,
      firstHeight: firstText,
      maxFontSize: base,
      minFontSize: minimum,
    );
    final pages = <PdfLogicalPage>[];
    for (final (index, passage) in fit.passages.indexed) {
      if (index > 0) {
        pages.addAll(
          _textOnlyPages(g, page, passage, fit.fontSize, withFooter: true),
        );
        continue;
      }
      final textHeight = fitter.heightOf(passage, fit.fontSize, textWidth);
      final panelHeight = math.min(panelMax, textHeight + 2 * padV + 12 * k);
      pages.add(
        PdfLogicalPage(
          geometry: g,
          build: (spine, number) {
            final inset = _booklet ? g.bindingInset : 0.0;
            final left = g.margin + (spine == BookletSpine.left ? inset : 0);
            final right = g.margin + (spine == BookletSpine.right ? inset : 0);
            return pw.Directionality(
              textDirection: layout.textDirection,
              child: pw.Container(
                width: g.width,
                height: g.height,
                color: look.palette.wash,
                child: pw.Stack(
                  children: <pw.Widget>[
                    pw.Positioned.fill(
                      child: _picture(picture, g.width, g.height, bleed: true),
                    ),
                    pw.Positioned(
                      left: left,
                      right: right,
                      top: g.margin,
                      child: _badge(g, page, floating: true),
                    ),
                    pw.Positioned(
                      left: left,
                      right: right,
                      bottom: g.margin,
                      child: _prosePanel(
                        g,
                        width: w,
                        height: panelHeight,
                        fontSize: fit.fontSize,
                        passage: passage,
                        titled: false,
                        bar: false,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }
    return pages;
  }

  /// A page that carries only words: a continued passage or a picture-free page.
  List<PdfLogicalPage> _textOnlyPages(
    PdfPageGeometry g,
    StoryPage page,
    String passage,
    double fontSize, {
    required bool withFooter,
  }) {
    final w = _contentWidth(g);
    return <PdfLogicalPage>[
      _page(
        g,
        (number) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: <pw.Widget>[
            _badge(g, page),
            pw.Expanded(
              child: _prosePanel(
                g,
                width: w,
                fontSize: fontSize,
                passage: passage,
                titled: false,
              ),
            ),
            _footer(g, number),
          ],
        ),
      ),
    ];
  }

  /// Landscape page: picture on the reading-start side, words beside it.
  List<PdfLogicalPage> _sidewaysPages(
    PdfPageGeometry g,
    StoryPage page,
    pw.MemoryImage? picture,
  ) {
    final k = _k(g);
    final w = _contentWidth(g);
    final h = _contentHeight(g);
    final gap = 22 * k;
    final pictureWidth = picture == null ? 0.0 : w * 0.54;
    final columnWidth = picture == null ? w : w - pictureWidth - gap;
    final badgeH = _badgeHeight(g);
    final footerH = _footerHeight(g);
    final bodyH = h - badgeH - footerH;
    final padH = 20 * k;
    final padV = 16 * k;
    final textWidth = columnWidth - 2 * padH - 6 * k;
    final barH = 3 * k + 14 * k;
    final titleH = 19 * g.typeScale * _lineStep + 12 * k;
    final base = _body(g, 15.5);
    final minimum = math.max(9.0, base * 0.78);
    final follow = bodyH - 2 * padV - barH;
    final fit = fitter.fit(
      page.text,
      width: textWidth,
      height: follow,
      firstHeight: picture == null ? follow - titleH : follow,
      maxFontSize: base,
      minFontSize: minimum,
    );
    return <PdfLogicalPage>[
      for (final (index, passage) in fit.passages.indexed)
        _page(g, (number) {
          final withPicture = index == 0 && picture != null;
          final column = pw.SizedBox(
            width: withPicture ? columnWidth : w,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: <pw.Widget>[
                _badge(g, page),
                pw.Expanded(
                  child: _prosePanel(
                    g,
                    width: withPicture ? columnWidth : w,
                    fontSize: fit.fontSize,
                    passage: passage,
                    titled: index == 0 && picture == null,
                  ),
                ),
                _footer(g, number),
              ],
            ),
          );
          if (!withPicture) return column;
          return pw.Row(
            children: <pw.Widget>[
              _picture(picture, pictureWidth, h),
              pw.SizedBox(width: gap),
              column,
            ],
          );
        }),
    ];
  }

  /// Questions to talk about, each with lines to answer on.
  PdfLogicalPage questions() {
    final name = story.content.request.heroName;
    final items = <String>[
      text.pdfQuestionFavourite,
      text.pdfQuestionKind,
      text.pdfQuestionFeeling(name),
      text.pdfQuestionYou,
    ];
    return _fittedSheet(
      _upright,
      (g) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          _heading(text.pdfQuestionsHeading, 26),
          pw.SizedBox(height: 26),
          for (final question in items) ...<pw.Widget>[
            _card(
              g,
              pad: 20,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  PdfBookText(
                    question,
                    style: pw.TextStyle(
                      fontSize: 14.5,
                      lineSpacing: 5,
                      color: look.palette.ink,
                    ),
                  ),
                  _line(30),
                  _line(28),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  /// A draw-and-write page.
  PdfLogicalPage activity() {
    return _fittedSheet(
      _upright,
      (g) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          _heading(text.pdfActivityHeading, 26),
          pw.SizedBox(height: 24),
          _label(text.pdfActivityDraw),
          pw.SizedBox(height: 8),
          pw.Container(
            height: 330,
            alignment: layout.isRtl
                ? pw.Alignment.bottomLeft
                : pw.Alignment.bottomRight,
            padding: const pw.EdgeInsets.all(14),
            decoration: _decoration(width: 1.5),
            child: _symbol(
              kingdomSymbol ?? KingdomSymbol.sparkles,
              30,
              look.palette.soft,
            ),
          ),
          pw.SizedBox(height: 26),
          _label(text.pdfActivityWord),
          _line(30),
          pw.SizedBox(height: 26),
          _label(text.pdfActivityRemember),
          _line(30),
          _line(28),
        ],
      ),
    );
  }

  /// A reading certificate with lines for a date and a signature.
  PdfLogicalPage certificate() {
    final request = story.content.request;
    pw.Widget signLine(String label) => pw.Expanded(
      child: pw.Column(
        children: <pw.Widget>[
          pw.Container(height: 1, color: look.palette.accent),
          pw.SizedBox(height: 6),
          PdfBookText(
            label,
            style: pw.TextStyle(fontSize: 11, color: look.palette.ink),
          ),
        ],
      ),
    );
    return _fittedSheet(
      _storyGeometry,
      center: true,
      (g) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 34, vertical: 46),
        decoration: _decoration(width: 4, accent: true, extra: 6),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: <pw.Widget>[
            _symbol(
              kingdomSymbol ?? KingdomSymbol.sparkles,
              64,
              look.palette.accent,
            ),
            pw.SizedBox(height: 22),
            _heading(text.pdfCertificateHeading, 30),
            pw.SizedBox(height: 28),
            PdfBookText(
              request.heroName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                font: fonts.display,
                fontFallback: fonts.fallbacks,
                fontSize: 28,
                color: look.palette.accent,
                lineSpacing: 3,
              ),
            ),
            pw.SizedBox(height: 18),
            PdfBookText(
              text.pdfCertificateBody(story.content.title),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: 15,
                lineSpacing: 7,
                color: look.palette.ink,
              ),
            ),
            pw.SizedBox(height: 48),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                if (options.showDate) ...<pw.Widget>[
                  signLine(text.pdfCertificateDate),
                  pw.SizedBox(width: 40),
                ],
                signLine(text.pdfCertificateSigned),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The closing sheet: the lesson and the app mark.
  PdfLogicalPage backCover() {
    final g = _storyGeometry;
    final k = _k(g);
    return _page(
      g,
      (_) => pw.Center(
        child: _fit(
          pw.SizedBox(
            width: _contentWidth(g),
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: <pw.Widget>[
                _display(text.pdfTheEnd, 30 * g.typeScale * look.typeBoost),
                pw.SizedBox(height: 36 * k),
                _card(
                  g,
                  pad: 30 * k,
                  child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    children: <pw.Widget>[
                      _display(
                        text.pdfMoralHeading,
                        15 * g.typeScale,
                        color: look.palette.accent,
                      ),
                      pw.SizedBox(height: 14 * k),
                      PdfBookText(
                        pdfClosingWords(story, text),
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 14 * g.typeScale * look.typeBoost,
                          lineSpacing: 6,
                          color: look.palette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40 * k),
                _brandMark(size: 34 * k),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// An empty page that pads a booklet to whole sheets.
  PdfLogicalPage blank() => _page(_storyGeometry, (_) => pw.SizedBox.shrink());

  // ------------------------------------------------------------- helpers ---

  /// The page question and activity sheets print on: always upright, because
  /// they are tall forms that a sideways page would squeeze.
  PdfPageGeometry get _upright => portrait;

  /// A sheet whose content is scaled down to fit, never clipped.
  PdfLogicalPage _fittedSheet(
    PdfPageGeometry g,
    pw.Widget Function(PdfPageGeometry g) content, {
    bool center = false,
  }) {
    final width = math.min(495.0, _contentWidth(g));
    return _page(
      g,
      (_) => pw.FittedBox(
        fit: pw.BoxFit.scaleDown,
        alignment: center ? pw.Alignment.center : pw.Alignment.topCenter,
        child: pw.SizedBox(
          width: width,
          child: pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 3),
            child: content(g),
          ),
        ),
      ),
    );
  }

  /// Scales [child] down when it is bigger than the room it is given.
  pw.Widget _fit(pw.Widget child) {
    return pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: pw.Alignment.center,
      child: child,
    );
  }

  pw.BoxDecoration _decoration({
    double? width,
    bool accent = false,
    double extra = 0,
  }) {
    return pw.BoxDecoration(
      color: look.filled ? look.palette.panel : null,
      borderRadius: pw.BorderRadius.circular(look.corner + extra),
      border: pw.Border.all(
        color: accent ? look.palette.accent : look.palette.soft,
        width: width ?? look.line,
      ),
    );
  }

  pw.Widget _card(
    PdfPageGeometry g, {
    required double pad,
    required pw.Widget child,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: pw.EdgeInsets.symmetric(horizontal: pad, vertical: pad * 1.1),
      decoration: _decoration(extra: 6),
      child: child,
    );
  }

  pw.Widget _panelBox(
    PdfPageGeometry g, {
    required double width,
    required double pad,
    required pw.Widget child,
  }) {
    return pw.Container(
      width: width,
      padding: pw.EdgeInsets.all(pad),
      decoration: pw.BoxDecoration(
        color: look.palette.panel,
        borderRadius: pw.BorderRadius.circular(look.corner),
        border: pw.Border.all(color: look.palette.soft, width: look.line),
      ),
      child: child,
    );
  }

  pw.Widget _display(String value, double size, {PdfColor? color}) {
    return PdfBookText(
      value,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        font: fonts.display,
        fontFallback: fonts.fallbacks,
        fontSize: size,
        color: color ?? look.palette.ink,
        lineSpacing: 3,
      ),
    );
  }

  pw.Widget _heading(String value, double size) {
    return pw.Column(
      children: <pw.Widget>[
        _display(value, size),
        pw.SizedBox(height: 12),
        _rule(70),
      ],
    );
  }

  pw.Widget _rule(double width) {
    return pw.Container(
      width: width,
      height: look.filled ? 3 : 1,
      decoration: pw.BoxDecoration(
        color: look.palette.accent,
        borderRadius: pw.BorderRadius.circular(2),
      ),
    );
  }

  pw.Widget _label(String value) {
    return PdfBookText(
      value,
      style: pw.TextStyle(fontSize: 14.5, color: look.palette.accent),
    );
  }

  pw.Widget _line(double gap) {
    return pw.Container(
      margin: pw.EdgeInsets.only(top: gap),
      height: look.filled ? 1 : 0.5,
      color: look.palette.soft,
    );
  }

  pw.Widget _symbol(KingdomSymbol symbol, double size, PdfColor color) {
    return pw.CustomPaint(
      size: PdfPoint(size, size),
      painter: (canvas, area) => paintKingdomSymbol(
        canvas,
        area,
        symbol,
        color: color,
        background: look.palette.panel,
      ),
    );
  }

  /// A picture in its frame, or [ornament] when there is none to show.
  pw.Widget _picture(
    pw.MemoryImage? picture,
    double width,
    double height, {
    bool bleed = false,
    bool ornament = false,
  }) {
    if (picture == null) {
      if (!ornament) return pw.SizedBox(width: width, height: height);
      return pw.Container(
        width: width,
        height: height,
        decoration: _decoration(width: 1.5),
        child: pw.Center(
          child: _symbol(
            kingdomSymbol ?? KingdomSymbol.sparkles,
            math.min(120, math.min(width, height) * 0.4),
            look.palette.soft,
          ),
        ),
      );
    }
    final fit = pictureFit(
      picture.width ?? 0,
      picture.height ?? 0,
      width,
      height,
    );
    if (fit == pw.BoxFit.contain && !bleed) {
      // Shown whole: the frame hugs the picture instead of leaving bare sides.
      final pictureWidth = (picture.width ?? 1).toDouble();
      final pictureHeight = (picture.height ?? 1).toDouble();
      final scale = math.min(width / pictureWidth, height / pictureHeight);
      return pw.SizedBox(
        width: width,
        height: height,
        child: pw.Center(
          child: pw.Container(
            width: pictureWidth * scale,
            height: pictureHeight * scale,
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(look.corner),
              border: pw.Border.all(color: look.palette.soft, width: look.line),
              image: pw.DecorationImage(image: picture, fit: pw.BoxFit.cover),
            ),
          ),
        ),
      );
    }
    return pw.Container(
      width: width,
      height: height,
      decoration: pw.BoxDecoration(
        color: look.palette.panel,
        borderRadius: bleed ? null : pw.BorderRadius.circular(look.corner),
        border: bleed
            ? null
            : pw.Border.all(color: look.palette.soft, width: look.line),
        image: pw.DecorationImage(
          image: picture,
          fit: fit,
          alignment: pw.Alignment.center,
        ),
      ),
    );
  }

  double _badgeHeight(PdfPageGeometry g) => 11 * g.typeScale * 1.5 + 12 + 14;

  double _footerHeight(PdfPageGeometry g) => 12 + 15 * g.typeScale;

  /// The page-number badge, in the corner reading starts from.
  pw.Widget _badge(PdfPageGeometry g, StoryPage page, {bool floating = false}) {
    final label = text.pdfPageBadge(page.number, story.content.pages.length);
    final fill = look.filled || floating;
    return pw.Container(
      height: _badgeHeight(g),
      alignment: layout.badgeAlignment,
      padding: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: pw.BoxDecoration(
          color: fill ? look.palette.accent : null,
          borderRadius: pw.BorderRadius.circular(14),
          border: fill
              ? null
              : pw.Border.all(color: look.palette.accent, width: look.line),
        ),
        child: PdfBookText(
          label,
          style: pw.TextStyle(
            font: fonts.display,
            fontFallback: fonts.fallbacks,
            fontSize: 11 * g.typeScale,
            color: fill ? look.palette.onAccent : look.palette.ink,
          ),
        ),
      ),
    );
  }

  /// The words of one page on a soft panel.
  pw.Widget _prosePanel(
    PdfPageGeometry g, {
    required double width,
    double? height,
    required double fontSize,
    required String passage,
    required bool titled,
    bool bar = true,
  }) {
    final k = _k(g);
    return pw.Container(
      width: width,
      height: height,
      padding: layout.isRtl
          ? pw.EdgeInsets.fromLTRB(22 * k, 18 * k, 28 * k, 18 * k)
          : pw.EdgeInsets.fromLTRB(28 * k, 18 * k, 22 * k, 18 * k),
      decoration: pw.BoxDecoration(
        color: look.filled ? look.palette.panel : null,
        borderRadius: pw.BorderRadius.circular(look.corner),
        border: pw.Border.all(color: look.palette.soft, width: look.line),
      ),
      child: pw.FittedBox(
        fit: pw.BoxFit.scaleDown,
        alignment: pw.Alignment.center,
        child: pw.SizedBox(
          width: width - 50 * k,
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              if (titled) ...<pw.Widget>[
                pw.Container(
                  alignment: layout.accentBarAlignment,
                  child: PdfBookText(
                    story.content.title,
                    style: pw.TextStyle(
                      font: fonts.display,
                      fontFallback: fonts.fallbacks,
                      fontSize: 19 * g.typeScale * look.typeBoost,
                      color: look.palette.ink,
                    ),
                  ),
                ),
                pw.SizedBox(height: 14 * k),
              ],
              if (bar) ...<pw.Widget>[
                pw.Container(
                  alignment: layout.accentBarAlignment,
                  child: _rule(48 * k),
                ),
                pw.SizedBox(height: 16 * k),
              ],
              // Some Arabic letters reach a little past their own width; without
              // this edge the scaling box would shave the first one of a line.
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                child: PdfBookText(
                  passage,
                  textAlign: pw.TextAlign.start,
                  style: _proseStyle(fontSize),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A small plate for the app mark over a full-bleed picture.
  pw.Widget _brandPlate(PdfPageGeometry g) {
    final k = _k(g);
    return pw.Container(
      padding: pw.EdgeInsets.symmetric(horizontal: 14 * k, vertical: 4 * k),
      decoration: pw.BoxDecoration(
        color: look.palette.panel,
        borderRadius: pw.BorderRadius.circular(look.corner),
      ),
      child: _brandMark(size: 26 * k),
    );
  }

  /// The small app mark; the Latin brand always reads left to right.
  pw.Widget _brandMark({double size = 34}) {
    const colors = <PdfColor>[
      PdfColor.fromInt(0xFF653CCB),
      PdfColor.fromInt(0xFFD4386D),
      PdfColor.fromInt(0xFF087F8A),
      PdfColor.fromInt(0xFFE46213),
      PdfColor.fromInt(0xFF7442C9),
      PdfColor.fromInt(0xFF027C99),
      PdfColor.fromInt(0xFFC52F65),
    ];
    final mono = !look.filled;
    return pw.Directionality(
      textDirection: pw.TextDirection.ltr,
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: <pw.Widget>[
          for (final (index, letter)
              in _brandName
                  .replaceAll(' ', '')
                  .split('')
                  .indexed) ...<pw.Widget>[
            if (index == 3) pw.SizedBox(width: size * .19),
            PdfBookText(
              letter,
              style: pw.TextStyle(
                font: fonts.wordmark,
                fontSize: size,
                color: mono ? look.palette.ink : colors[index],
              ),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _footer(PdfPageGeometry g, int number) {
    return pw.Container(
      height: _footerHeight(g),
      alignment: pw.Alignment.bottomCenter,
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: <pw.Widget>[
          _brandMark(size: 13 * g.typeScale),
          pw.SizedBox(width: 8),
          PdfBookText(
            '$number',
            style: pw.TextStyle(
              fontSize: 10 * g.typeScale,
              color: look.palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
