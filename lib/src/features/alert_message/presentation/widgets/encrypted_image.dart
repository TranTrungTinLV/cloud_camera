library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EncryptedImage extends StatefulWidget {
  final String attachPicOrUrl; // either "{url}@{key}" or plain url
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget; // Error widget when image fails to load
  final bool isEncryption; // only decrypt when true

  const EncryptedImage({
    super.key,
    required this.attachPicOrUrl,
    required this.width,
    required this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.isEncryption = false,
  });

  @override
  State<EncryptedImage> createState() => _EncryptedImageState();
}

class _EncryptedImageState extends State<EncryptedImage> with AutomaticKeepAliveClientMixin {
  late final String _url;
  late final String _key;
  Widget? _cachedPlatformView;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final at = widget.attachPicOrUrl.lastIndexOf('@');
    final hasKey = at != -1;
    _url = hasKey ? widget.attachPicOrUrl.substring(0, at) : widget.attachPicOrUrl;
    _key = hasKey ? widget.attachPicOrUrl.substring(at + 1) : '';

    // Debug log
    debugPrint(
      '🖼️ [EncryptedImage] Init - URL: $_url, hasKey: $hasKey, keyLength: ${_key.length}, isEncryption: ${widget.isEncryption}',
    );

    // Pre-build platform view once
    if (widget.isEncryption && _key.isNotEmpty) {
      _cachedPlatformView = _buildPlatformView();
    }
  }

  Widget _buildPlatformView() {
    return Platform.isIOS
        ? UiKitView(
          viewType: 'tuya_encrypted_image_view',
          creationParams: {'url': _url, 'key': _key},
          creationParamsCodec: const StandardMessageCodec(),
        )
        : AndroidView(
          viewType: 'tuya_encrypted_image_view',
          creationParams: {'url': _url, 'key': _key},
          creationParamsCodec: const StandardMessageCodec(),
        );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final imageWidget = _buildImage();
    return _wrap(imageWidget);
  }

  Widget _buildImage() {
    // ✅ IMPORTANT: Cloud snapshot URLs already have authentication in query params
    // (Expires, OSSAccessKeyId, Signature), so load directly with Image.network
    // Only use encrypted platform view if we have a local encryption key
    if (!widget.isEncryption || _key.isEmpty) {
      debugPrint(
        '🖼️ [EncryptedImage] Loading with Image.network - isEncryption: ${widget.isEncryption}, hasKey: ${_key.isNotEmpty}',
      );
      return Image.network(
        _url,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        cacheWidth: (widget.width * 2).toInt(),
        cacheHeight: (widget.height * 2).toInt(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            debugPrint('✅ [EncryptedImage] Loaded successfully: $_url');
            return child;
          }
          return widget.placeholder ?? const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ [EncryptedImage] Load error: $error, URL: $_url');
          return widget.errorWidget ?? widget.placeholder ?? const Icon(Icons.broken_image);
        },
      );
    }

    // Use cached platform view to prevent flicker (for local encrypted images)
    return RepaintBoundary(child: _cachedPlatformView ?? _buildPlatformView());
  }

  Widget _wrap(Widget child) {
    final content = ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
      child: SizedBox(width: widget.width, height: widget.height, child: child),
    );
    if (widget.placeholder != null) {
      return Stack(children: [widget.placeholder!, content]);
    }
    return content;
  }
}
