extension FileTypeCheck on String {
  bool get isPdf {
    final parts = split('.');
    final ext = parts.length > 1 ? parts.last.toLowerCase() : '';
    return ext == 'pdf';
  }
}
