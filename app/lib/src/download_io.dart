import 'dart:io';

/// Saves the file next to the app's temporary directory and returns the
/// message the reader sees (the path where it landed).
Future<String?> downloadFile(String filename, String content,
    {String mime = 'text/plain'}) async {
  final dir = await Directory.systemTemp.createTemp('nalira');
  final file = File('${dir.path}/$filename');
  await file.writeAsString(content);
  return file.path;
}

Future<String?> pickTextFile() async => null;
