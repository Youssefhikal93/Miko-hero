/// Formats a byte count the way a parent reads a file size, in whole units.
///
/// Megabytes are decimal and carry one digit under ten, so "0.4 MB" and
/// "37 MB" both read naturally; the unit is the same in every language.
String formatFileSize(int bytes) {
  if (bytes < 1000 * 1000) {
    final kilobytes = (bytes / 1000).ceil();
    return '${kilobytes < 1 ? 1 : kilobytes} KB';
  }
  final megabytes = bytes / (1000 * 1000);
  return megabytes < 10
      ? '${megabytes.toStringAsFixed(1)} MB'
      : '${megabytes.round()} MB';
}
