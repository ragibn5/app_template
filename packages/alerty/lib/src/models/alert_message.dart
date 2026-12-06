import 'dart:convert';

import 'package:html/parser.dart' as html_parser;

/// What an alert's message says, and how it's written.
sealed class AlertMessage {
  /// Plain text, shown as written.
  const factory AlertMessage.plain(String text) = PlainAlertMessage;

  /// HTML, with inline styling only.
  const factory AlertMessage.html(String html) = HtmlAlertMessage;

  /// The message as text alone, such as for a notification.
  String get plainText;

  /// [text] made safe to put into an HTML message, such as a file name with
  /// `&` or `<` in it.
  static String escape(String text) {
    return const HtmlEscape(HtmlEscapeMode.element).convert(text);
  }
}

/// A message of plain text, shown as written.
final class PlainAlertMessage implements AlertMessage {
  /// The text.
  final String text;

  const PlainAlertMessage(this.text);

  @override
  String get plainText => text;
}

/// A message of HTML.
///
/// Note: Only inline styling is meant, such as `<b>` or
/// `<span style="color: green">`, on top of the dialog's own text style.
final class HtmlAlertMessage implements AlertMessage {
  /// The HTML.
  final String html;

  const HtmlAlertMessage(this.html);

  /// The text without its tags, a line break where it has `<br>`.
  @override
  String get plainText {
    final withLineBreaks = html.replaceAll(
      RegExp(r'<br\s*/?>', caseSensitive: false),
      '\n',
    );
    return html_parser.parseFragment(withLineBreaks).text ?? '';
  }
}
