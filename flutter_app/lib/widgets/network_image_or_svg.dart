import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders network SVGs or regular images with a single widget.
class NetworkImageOrSvg extends StatelessWidget {
  final String url;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final ColorFilter? colorFilter;
  final Widget? placeholder;
  final Widget? errorWidget;

  const NetworkImageOrSvg({
    super.key,
    required this.url,
    this.fit,
    this.width,
    this.height,
    this.colorFilter,
    this.placeholder,
    this.errorWidget,
  });

  bool get _isSvg => url.toLowerCase().endsWith('.svg');

  Future<String?> _fetchSvgString() async {
    final client = HttpClient();
    try {
      final uri = Uri.parse(url);
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) return null;

      final bytes = await consolidateHttpClientResponseBytes(response);
      final contentType = response.headers.contentType?.mimeType ?? '';
      final svgText = utf8.decode(bytes, allowMalformed: true);
      final looksSvg = svgText.contains('<svg');

      if (contentType == 'image/svg+xml' || contentType == 'text/xml' || contentType == 'application/xml') {
        return svgText;
      }

      return looksSvg ? svgText : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSvg) {
      return FutureBuilder<String?>(
        future: _fetchSvgString(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return placeholder ?? const SizedBox.shrink();
          }
          final data = snapshot.data;
          if (data == null || !data.contains('<svg')) {
            return errorWidget ?? const Icon(Icons.broken_image);
          }
          try {
            return SvgPicture.string(
              data,
              width: width,
              height: height,
              fit: fit ?? BoxFit.contain,
              colorFilter: colorFilter,
            );
          } catch (_) {
            return errorWidget ?? const Icon(Icons.broken_image);
          }
        },
      );
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => errorWidget ?? const Icon(Icons.broken_image),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return placeholder ?? const SizedBox.shrink();
      },
    );
  }
}
