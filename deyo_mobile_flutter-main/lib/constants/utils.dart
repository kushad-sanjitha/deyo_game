import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttermoji/fluttermojiFunctions.dart';
import 'package:xml/xml.dart' as xml;

void showSnackBar(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
    ),
  );
}

class FluttermojiCache {
  static final Map<String, String> _cache = {};

  static final _pngCache = <String, Uint8List>{};

  static String getCachedSvg(String fluttermoji) {
    return _cache.putIfAbsent(
      fluttermoji,
      () => FluttermojiFunctions().decodeFluttermojifromString(fluttermoji),
    );
  }
}

Future<Uint8List?> svgToPng(String svgString) async {
  final document = xml.XmlDocument.parse(svgString);
  final svgElement = document.rootElement;
  final widthAttribute = svgElement.getAttribute('width')!.replaceAll("px", "");
  final heightAttribute =
      svgElement.getAttribute('height')!.replaceAll("px", "");

  final svgDrawableRoot =
      await vg.loadPicture(SvgStringLoader(svgString), null);
  final image = await svgDrawableRoot.picture.toImage(
      int.parse(widthAttribute.toString()),
      int.parse(heightAttribute.toString()));
  ByteData? bytes = await image.toByteData(format: ImageByteFormat.png);

  return bytes?.buffer.asUint8List();
}
