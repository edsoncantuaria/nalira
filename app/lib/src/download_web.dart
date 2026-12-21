import 'dart:async';
import 'dart:html' as html;

/// Triggers the browser download of a generated file.
Future<String?> downloadFile(String filename, String content,
    {String mime = 'text/plain'}) async {
  final blob = html.Blob([content], mime);
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url);
  anchor.setAttribute('download', filename);
  anchor.click();
  html.Url.revokeObjectUrl(url);
  return filename;
}

/// Opens the own hidden file input and reads a picked text file (OPML).
Future<String?> pickTextFile() async {
  final input = html.FileUploadInputElement()..accept = '.opml,.xml,text/xml';
  input.style.display = 'none';
  html.document.body!.children.add(input);
  final completer = Completer<String?>();
  input.onChange.listen((event) {
    final files = input.files;
    if (files == null || files.isEmpty) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final reader = html.FileReader();
    reader.onLoadEnd.listen((_) {
      if (!completer.isCompleted) {
        completer.complete(reader.result as String?);
      }
    });
    reader.readAsText(files.first);
  });
  input.click();
  return completer.future;
}
