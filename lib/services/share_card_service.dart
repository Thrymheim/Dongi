// ساخت تصویر کارت، ذخیره در فایل موقت، اشتراک‌گذاری و ذخیره در گالری
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../utils/strings.dart';

class ShareCardService {
  const ShareCardService();

  /// تصویر PNG از RepaintBoundary؛ خروجی ۱:۱ با pixelRatio ۳ حدود ۱۰۸۰×۱۰۸۰ است
  Future<Uint8List?> capture(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
  }) async {
    final RenderObject? object = boundaryKey.currentContext?.findRenderObject();
    if (object is! RenderRepaintBoundary) return null;

    final ui.Image image = await object.toImage(pixelRatio: pixelRatio);
    try {
      final ByteData? data =
          await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// نوشتن تصویر در پوشه‌ی موقت اپ
  Future<File> writeTempFile(Uint8List bytes) async {
    final Directory directory = await getTemporaryDirectory();
    final String path =
        '${directory.path}/dongi_result_${DateTime.now().millisecondsSinceEpoch}.png';
    return File(path).writeAsBytes(bytes, flush: true);
  }

  /// اشتراک‌گذاری فایل تصویر همراه یک متن کوتاه
  Future<void> share(File file, {String? text}) async {
    await Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: 'image/png')],
      text: text ?? AppStrings.shareSubject,
      subject: AppStrings.shareSubject,
    );
  }

  /// ذخیره در گالری؛ false یعنی مجوز داده نشد یا ذخیره شکست خورد
  Future<bool> saveToGallery(File file) async {
    try {
      if (!await Gal.hasAccess()) {
        final bool granted = await Gal.requestAccess();
        if (!granted) return false;
      }
      await Gal.putImage(file.path);
      return true;
    } on GalException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
