import 'dart:io';
import 'dart:typed_data';

/// يزيل من الصورة أو الفيديو مكان التصوير واسم الجهاز وما شابه.
/// يبقى اتجاه الصورة كي لا تُعرض مائلة.
Future<void> removePrivateMetadata(File file) async {
  final head = await file.openRead(0, 12).expand((bytes) => bytes).toList();
  if (_startsWith(head, _jpegMark)) {
    await file.writeAsBytes(cleanJpeg(await file.readAsBytes()), flush: true);
  } else if (_startsWith(head, _pngMark)) {
    await file.writeAsBytes(cleanPng(await file.readAsBytes()), flush: true);
  } else if (head.length == 12 && _name(head, 4) == 'ftyp') {
    await _cleanVideo(file);
  }
}

const _jpegMark = [0xFF, 0xD8, 0xFF];
const _pngMark = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

bool _startsWith(List<int> bytes, List<int> mark) =>
    bytes.length >= mark.length &&
    Iterable<int>.generate(mark.length).every((i) => bytes[i] == mark[i]);

String _name(List<int> bytes, int offset) =>
    String.fromCharCodes(bytes, offset, offset + 4);

/// يحذف مقاطع EXIF وXMP وIPTC والتعليق.
Uint8List cleanJpeg(Uint8List bytes) {
  const exif = 0xE1, iptc = 0xED, comment = 0xFE, scan = 0xDA;
  final data = ByteData.sublistView(bytes);
  final kept = BytesBuilder(copy: false);
  var orientation = 1;
  var offset = 2;
  while (offset + 4 <= bytes.length && bytes[offset] == 0xFF) {
    final marker = bytes[offset + 1];
    if (marker == scan) break;
    final end = offset + 2 + data.getUint16(offset + 2);
    if (end > bytes.length) break;
    final segment = Uint8List.sublistView(bytes, offset, end);
    if (marker == exif) {
      orientation = _orientationIn(segment) ?? orientation;
    } else if (marker != iptc && marker != comment) {
      kept.add(segment);
    }
    offset = end;
  }
  return (BytesBuilder(copy: false)
        ..add(const [0xFF, 0xD8])
        ..add(orientation == 1 ? const [] : _orientationSegment(orientation))
        ..add(kept.takeBytes())
        ..add(Uint8List.sublistView(bytes, offset)))
      .takeBytes();
}

int? _orientationIn(Uint8List segment) {
  const tiff = 10;
  if (segment.length < tiff + 8 || _name(segment, 4) != 'Exif') return null;
  final data = ByteData.sublistView(segment, tiff);
  final order = data.getUint8(0) == 0x49 ? Endian.little : Endian.big;
  final directory = data.getUint32(4, order);
  if (directory + 2 > data.lengthInBytes) return null;
  final count = data.getUint16(directory, order);
  for (var i = 0; i < count; i++) {
    final entry = directory + 2 + i * 12;
    if (entry + 12 > data.lengthInBytes) return null;
    if (data.getUint16(entry, order) == 0x0112) {
      final value = data.getUint16(entry + 8, order);
      return value >= 1 && value <= 8 ? value : null;
    }
  }
  return null;
}

/// مقطع EXIF ليس فيه إلا الاتجاه.
List<int> _orientationSegment(int orientation) => [
      0xFF, 0xE1, 0x00, 0x22, // العلامة والطول
      0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // Exif
      0x4D, 0x4D, 0x00, 0x2A, 0x00, 0x00, 0x00, 0x08, // رأس TIFF
      0x00, 0x01, 0x01, 0x12, 0x00, 0x03, // وسم واحد: الاتجاه
      0x00, 0x00, 0x00, 0x01, 0x00, orientation, 0x00, 0x00,
      0x00, 0x00, 0x00, 0x00,
    ];

/// يحذف مقاطع EXIF والنصوص والتاريخ.
Uint8List cleanPng(Uint8List bytes) {
  const private = {'eXIf', 'tEXt', 'zTXt', 'iTXt', 'tIME'};
  final data = ByteData.sublistView(bytes);
  final kept = BytesBuilder(copy: false)..add(_pngMark);
  var offset = _pngMark.length;
  while (offset + 12 <= bytes.length) {
    final end = offset + 12 + data.getUint32(offset);
    if (end > bytes.length) break;
    if (!private.contains(_name(bytes, offset + 4))) {
      kept.add(Uint8List.sublistView(bytes, offset, end));
    }
    offset = end;
  }
  kept.add(Uint8List.sublistView(bytes, offset));
  return kept.takeBytes();
}

/// يسمّي صناديق الوصف في mp4 وmov صناديق فارغة ويمحو محتواها. يبقى طولها
/// كما هو، فلا تتغير مواضع الصوت والصورة.
Future<void> _cleanVideo(File file) async {
  final access = await file.open(mode: FileMode.append);
  try {
    await _cleanBoxes(access, 0, await access.length());
  } finally {
    await access.close();
  }
}

Future<void> _cleanBoxes(RandomAccessFile file, int start, int end) async {
  var offset = start;
  while (offset + 8 <= end) {
    await file.setPosition(offset);
    final head = await file.read(16);
    final data = ByteData.sublistView(head);
    var header = 8;
    var size = data.getUint32(0);
    if (size == 0) size = end - offset;
    if (size == 1 && head.length == 16) {
      header = 16;
      size = data.getUint64(8);
    }
    if (size < header || offset + size > end) return;
    switch (_name(head, 4)) {
      case 'moov' || 'trak':
        await _cleanBoxes(file, offset + header, offset + size);
      case 'udta' || 'meta' || 'uuid':
        await file.setPosition(offset + 4);
        await file.writeFrom('free'.codeUnits);
        await file.setPosition(offset + header);
        await file.writeFrom(Uint8List(size - header));
    }
    offset += size;
  }
}
