import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

Widget mapFrame(String query) => HtmlElementView.fromTagName(
  key: ValueKey(query),
  tagName: 'iframe',
  onElementCreated: (element) {
    final frame = element as web.HTMLIFrameElement;
    frame
      ..title = 'Google Maps'
      ..src = Uri.https('www.google.com', '/maps', {
        'q': query,
        'z': '16',
        'output': 'embed',
        'hl': 'es',
      }).toString()
      ..style.border = '0'
      ..style.height = '100%'
      ..style.width = '100%';
  },
);
