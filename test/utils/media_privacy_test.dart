import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran/utils/media_privacy.dart';

const _place = 'PLACE+21.42+39.82';

List<int> _box(String name, List<int> content) => [
      ...(ByteData(4)..setUint32(0, content.length + 8)).buffer.asUint8List(),
      ...name.codeUnits,
      ...content,
    ];

/// مقطع EXIF فيه الاتجاه ثم نص المكان.
List<int> _exif(int orientation) {
  final content = [
    ...'Exif\u0000\u0000II*\u0000'.codeUnits,
    8, 0, 0, 0, 1, 0, //
    0x12, 0x01, 3, 0, 1, 0, 0, 0, orientation, 0, 0, 0, 0, 0, 0, 0,
    ..._place.codeUnits,
  ];
  return [0xFF, 0xE1, 0, content.length + 2, ...content];
}

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('media_privacy'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<List<int>> clean(List<int> bytes) async {
    final file = File('${folder.path}/file')..writeAsBytesSync(bytes);
    await removePrivateMetadata(file);
    return file.readAsBytesSync();
  }

  test('الصورة تفقد مكانها ويبقى اتجاهها', () async {
    final picture = [
      0xFF,
      0xDB,
      0,
      4,
      1,
      2,
      0xFF,
      0xDA,
      0,
      2,
      9,
      9,
      0xFF,
      0xD9
    ];
    final cleaned = await clean([0xFF, 0xD8, ..._exif(6), ...picture]);
    expect(latin1.decode(cleaned), isNot(contains(_place)));
    expect(cleaned.sublist(cleaned.length - picture.length), picture);
    // تنظيفها ثانية لا يغيّرها، أي إن الاتجاه مقروء في ناتج الأولى.
    expect(cleaned, hasLength(2 + 36 + picture.length));
    expect(await clean(cleaned), cleaned);

    final upright = await clean([0xFF, 0xD8, ..._exif(1), ...picture]);
    expect(upright, [0xFF, 0xD8, ...picture]);
  });

  test('PNG يفقد نصوصه', () async {
    List<int> chunk(String name, List<int> content) =>
        [0, 0, 0, content.length, ...name.codeUnits, ...content, 0, 0, 0, 0];
    const mark = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    final pixels = [
      ...chunk('IDAT', [1, 2]),
      ...chunk('IEND', [])
    ];
    expect(
      await clean([...mark, ...chunk('tEXt', _place.codeUnits), ...pixels]),
      [...mark, ...pixels],
    );
  });

  test('الفيديو يفقد مكانه ولا تتحرك مواضعه', () async {
    final before = [
      ..._box('ftyp', 'qt  0000'.codeUnits),
      ..._box('moov', [
        ..._box('trak', _box('udta', _place.codeUnits)),
        ..._box('meta', _place.codeUnits),
      ]),
      ..._box('mdat', 'pixels'.codeUnits),
    ];
    final after = await clean(before);
    expect(after, hasLength(before.length));
    expect(latin1.decode(after), isNot(contains(_place)));
    expect(latin1.decode(after), endsWith('mdatpixels'));
  });

  test('ملف مبتور أو مجهول يبقى كما هو', () async {
    for (final bytes in [
      <int>[],
      'hello'.codeUnits,
      [0xFF, 0xD8, 0xFF, 0xE1, 0xFF, 0xFF, 1],
    ]) {
      expect(await clean(bytes), bytes);
    }
  });
}
