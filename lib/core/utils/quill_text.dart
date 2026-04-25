import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart' show Document;

import '../../data/models/post.dart';

String plainTextFromQuillContentJson(String contentJson) {
  try {
    final dynamic decoded = jsonDecode(contentJson);
    if (decoded is! List) return '';
    final doc = Document.fromJson(decoded);
    return doc.toPlainText();
  } catch (_) {
    return '';
  }
}

/// Accepts either legacy Quill Delta JSON (a JSON array string) or plain text.
///
/// Returns a best-effort plain-text representation.
String normalizeContentToPlainText(String content) {
  final trimmed = content.trim();
  if (trimmed.isEmpty) return '';
  try {
    final dynamic decoded = jsonDecode(trimmed);
    if (decoded is List) {
      return Document.fromJson(decoded).toPlainText().trim();
    }
  } catch (_) {
    // Not JSON, treat as plain.
  }
  return content;
}

/// Plain-text for system share: optional title, then message body.
String buildPostShareText(PostListItem item) {
  final buf = StringBuffer();
  final title = item.post.title?.trim();
  if (title != null && title.isNotEmpty) {
    buf.writeln(title);
    buf.writeln();
  }
  final body = normalizeContentToPlainText(item.post.content).trim();
  buf.write(body);
  return buf.toString().trim();
}
