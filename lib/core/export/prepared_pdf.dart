import 'dart:typed_data';

/// Why a page that expected a picture printed without one.
enum PdfPictureGapReason {
  /// This device holds no picture for the page.
  missing,

  /// A stored picture exists but could not be read.
  unreadable,

  /// The picture is one flat tone, so no lines could be drawn from it.
  blank,

  /// The picture is too pale or soft for clear lines.
  lowContrast,
}

/// One story page whose picture is absent from the printable document.
class PdfPictureGap {
  /// Creates a gap for story page [pageNumber] (1-based, as the child sees it).
  const PdfPictureGap({
    required this.pageNumber,
    required this.reason,
    this.bookTitle,
  });

  /// The story page number, matching the "Page x of y" the child reads.
  final int pageNumber;

  /// Whether the picture was never here or could not be read.
  final PdfPictureGapReason reason;

  /// The book this page belongs to when one document holds several (the family
  /// volume), so the preview can list gaps per book; null for a single book.
  final String? bookTitle;
}

/// A finished, ready-to-save PDF together with what is known about it.
///
/// The preview shows exactly [bytes] and saving writes exactly [bytes], so
/// what the parent approves is what lands in the file. Every printable
/// edition (story book, personal covers, colouring book, family volume) hands
/// the preview one of these rather than a story.
class PreparedPdf {
  /// Wraps finished [bytes] under a save-ready [fileName].
  const PreparedPdf({
    required this.bytes,
    required this.fileName,
    required this.title,
    this.gaps = const <PdfPictureGap>[],
  });

  /// The complete PDF file.
  final Uint8List bytes;

  /// The name the save dialog proposes, extension included.
  final String fileName;

  /// The heading the preview shows above the document.
  final String title;

  /// Pages that print without the picture they expected; empty when complete.
  final List<PdfPictureGap> gaps;
}
