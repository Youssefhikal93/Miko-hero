/// Which side of a folded sheet a page sits against.
enum BookletSpine {
  /// The page is on its own, with no fold to leave room for.
  none,

  /// The fold is at the page's left edge.
  left,

  /// The fold is at the page's right edge.
  right,
}

/// What one face of one printed sheet carries: a page on its left half and a
/// page on its right half, each as an index into the book's page list.
class BookletFace {
  /// Creates a face from its two page indices.
  const BookletFace(this.left, this.right);

  /// Index of the page on the left half of the face.
  final int left;

  /// Index of the page on the right half of the face.
  final int right;

  @override
  bool operator ==(Object other) =>
      other is BookletFace && other.left == left && other.right == right;

  @override
  int get hashCode => Object.hash(left, right);

  @override
  String toString() => '$left|$right';
}

/// Places a book's pages two to a face so the printed sheets, printed on both
/// sides (flipped on the short edge) and folded in half, read in order.
///
/// Pure arithmetic with no drawing: the physical order is the part that is easy
/// to get wrong, so it is tested on its own for every page count.
class BookletPlan {
  /// Plans a book of [pageCount] pages. Pages are counted from 0 in reading
  /// order; [rtl] mirrors every sheet so a right-to-left book opens from the
  /// right, with its spine on the right.
  BookletPlan(this.pageCount, {required this.rtl})
    : paddedCount = pageCount <= 0 ? 0 : ((pageCount + 3) ~/ 4) * 4;

  /// Number of real pages.
  final int pageCount;

  /// Whether the book reads right to left.
  final bool rtl;

  /// [pageCount] rounded up to a whole number of sheets (four pages each).
  /// Indices from [pageCount] up to this are blank padding.
  final int paddedCount;

  /// Number of sheets of paper.
  int get sheetCount => paddedCount ~/ 4;

  /// Blank pages added to reach a whole sheet.
  int get blankCount => paddedCount - pageCount;

  /// Every printed face in printing order: the front of sheet one, the back of
  /// sheet one, the front of sheet two, and so on.
  ///
  /// Left to right, sheet `k` carries `N-1-2k | 2k` on its front and
  /// `2k+1 | N-2-2k` on its back (N is [paddedCount]); a right-to-left book
  /// swaps the halves of every face.
  List<BookletFace> get faces {
    final last = paddedCount - 1;
    final faces = <BookletFace>[];
    for (var sheet = 0; sheet < sheetCount; sheet++) {
      final front = BookletFace(last - 2 * sheet, 2 * sheet);
      final back = BookletFace(2 * sheet + 1, last - 1 - 2 * sheet);
      faces
        ..add(rtl ? BookletFace(front.right, front.left) : front)
        ..add(rtl ? BookletFace(back.right, back.left) : back);
    }
    return faces;
  }

  /// Which edge of page [index] is the fold: a page on the right half of a
  /// face is folded along its left edge, one on the left half along its right.
  BookletSpine spineOf(int index) {
    for (final face in faces) {
      if (face.left == index) return BookletSpine.right;
      if (face.right == index) return BookletSpine.left;
    }
    return BookletSpine.none;
  }
}
