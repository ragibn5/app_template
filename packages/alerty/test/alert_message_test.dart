import 'package:alerty/alerty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('plainTextShouldBeTheTextAsWrittenIfPlain', () {
    expect(const AlertMessage.plain('a <b> & c').plainText, 'a <b> & c');
  });

  test('plainTextShouldDropTheTagsAndBreakLinesAtBrIfHtml', () {
    expect(
      const AlertMessage.html(
        'One <b>bold</b>&amp;<br>two <span style="color: red">red</span>',
      ).plainText,
      'One bold&\ntwo red',
    );
  });

  test('escapeShouldMakeAmpersandsAndAngleBracketsSafeForHtml', () {
    expect(
      AlertMessage.escape('Tom & <Jerry>.jpg'),
      'Tom &amp; &lt;Jerry&gt;.jpg',
    );
  });
}
