/// Placeholder when neither io nor html is available. Same signatures as
/// the platform implementations so callers stay valid.
Future<String?> downloadFile(String filename, String content,
    {String mime = 'text/plain'}) async {
  return null;
}

Future<String?> pickTextFile() async {
  return null;
}
