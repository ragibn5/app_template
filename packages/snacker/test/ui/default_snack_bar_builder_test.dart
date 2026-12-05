import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snacker/snacker.dart';

void main() {
  const builder = DefaultSnackBarBuilder();

  test('isASnackBarBuilder', () {
    expect(builder, isA<SnackBarBuilder>());
  });

  test('buildSnackBarShouldUseTheDefaultColorAndDuration', () {
    final snackBar = builder.buildSnackBar(SnackData.info(title: 'Hello'));

    expect(snackBar.duration, const Duration(seconds: 4));
    expect(snackBar.backgroundColor, const Color(0xFF2196F3));
  });
}
