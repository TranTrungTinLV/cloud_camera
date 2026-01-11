import 'dart:convert';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MotionAreaEditorScreen extends StatefulWidget {
  final TuyaCameraModel device;
  final String? dpJson;
  const MotionAreaEditorScreen({required this.device, super.key, this.backgroundPath, this.dpJson});

  final String? backgroundPath;
  @override
  State<MotionAreaEditorScreen> createState() => _MotionAreaEditorScreenState();
}

List<Rect> _handles(Rect rect, double size) {
  return [
    Rect.fromCenter(center: rect.topLeft, width: size, height: size),
    Rect.fromCenter(center: rect.topRight, width: size, height: size),
    Rect.fromCenter(center: rect.bottomLeft, width: size, height: size),
    Rect.fromCenter(center: rect.bottomRight, width: size, height: size),
  ];
}

class _MotionAreaEditorScreenState extends State<MotionAreaEditorScreen> {
  Size? _rawImageSize;
  // Kích thước khung vẽ (trùng khung ảnh)

  bool? isSaving;
  Rect region = Rect.fromLTWH(60, 60, 120, 100); // ví dụ mặc định
  bool _hasInitializedRegion = false;
  int? activeHandle;

  @override
  void initState() {
    super.initState();
    _resolveImageSize();
  }

  void _resolveImageSize() {
    if (widget.backgroundPath == null || widget.backgroundPath!.isEmpty) return;
    final img = Image.file(File(widget.backgroundPath!)).image;
    img
        .resolve(const ImageConfiguration())
        .addListener(
          ImageStreamListener((info, _) {
            setState(() {
              _rawImageSize = Size(info.image.width.toDouble(), info.image.height.toDouble());
            });
          }),
        );
  }

  // Tính rect ảnh sau khi BoxFit.contain trong boxW x boxH
  Rect _computeImageRect(double boxW, double boxH) {
    if (_rawImageSize == null) return Rect.fromLTWH(0, 0, boxW, boxH);
    final imgW = _rawImageSize!.width;
    final imgH = _rawImageSize!.height;
    final imgAR = imgW / imgH;
    final boxAR = boxW / boxH;

    double drawW, drawH, dx = 0, dy = 0;
    if (imgAR > boxAR) {
      // fit theo chiều ngang
      drawW = boxW;
      drawH = boxW / imgAR;
      dy = (boxH - drawH) / 2;
    } else {
      // fit theo chiều dọc
      drawH = boxH;
      drawW = boxH * imgAR;
      dx = (boxW - drawW) / 2;
    }
    return Rect.fromLTWH(dx, dy, drawW, drawH);
  }

  @override
  void dispose() {
    // khôi phục dọc khi thoát màn hình
    // SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("widget.dpJson::: ${widget.dpJson}");
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
          title: Text(
            S.of(context)!.config_area,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final boxW = constraints.maxWidth; // ✅ bề rộng thực tế sau padding
                    final boxH = 280.h;
                    final imageRect = _computeImageRect(boxW, boxH);
                    if (!_hasInitializedRegion && widget.dpJson != null) {
                      final map = jsonDecode(widget.dpJson!) as Map<String, dynamic>;
                      final r0 = map['region0'] as Map<String, dynamic>;
                      final x = (r0['x'] ?? 0) * imageRect.width / 100;
                      final y = (r0['y'] ?? 0) * imageRect.height / 100;
                      final w = (r0['xlen'] ?? 100) * imageRect.width / 100;
                      final h = (r0['ylen'] ?? 100) * imageRect.height / 100;

                      // LƯU region Ở HỆ TUYỆT ĐỐI (đã cộng offset)
                      region = Rect.fromLTWH(imageRect.left + x, imageRect.top + y, w, h);
                      _hasInitializedRegion = true;
                    }
                    return SizedBox(
                      width: boxW,
                      height: boxH,
                      child: Stack(
                        children: [
                          // Ảnh nền trong đúng khung
                          Positioned.fill(
                            child:
                                (widget.backgroundPath != null && widget.backgroundPath!.isNotEmpty)
                                    ? Image.file(
                                      File(widget.backgroundPath!),
                                      fit: BoxFit.contain, // giữ nguyên nếu bạn muốn
                                    )
                                    : Container(color: Colors.black12),
                          ),
                          // Overlay + gesture, clamp theo boxW/boxH thực
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanUpdate: (details) {
                                setState(() {
                                  if (activeHandle == null) {
                                    // move
                                    final dx = details.delta.dx;
                                    final dy = details.delta.dy;
                                    final newLeft = (region.left + dx).clamp(0.0, imageRect.width - region.width);
                                    final newTop = (region.top + dy).clamp(0.0, imageRect.height - region.height);
                                    region = Rect.fromLTWH(newLeft, newTop, region.width, region.height);
                                  } else {
                                    // resize
                                    Rect r = region;
                                    switch (activeHandle) {
                                      case 0: // topLeft
                                        r = Rect.fromLTRB(
                                          (r.left + details.delta.dx).clamp(0, r.right - 20),
                                          (r.top + details.delta.dy).clamp(0, r.bottom - 20),
                                          r.right,
                                          r.bottom,
                                        );
                                        break;
                                      case 1: // topRight
                                        r = Rect.fromLTRB(
                                          r.left,
                                          (r.top + details.delta.dy).clamp(0, r.bottom - 20),
                                          (r.right + details.delta.dx).clamp(r.left + 20, imageRect.width),
                                          r.bottom,
                                        );
                                        break;
                                      case 2: // bottomLeft
                                        r = Rect.fromLTRB(
                                          (r.left + details.delta.dx).clamp(0, r.right - 20),
                                          r.top,
                                          r.right,
                                          (r.bottom + details.delta.dy).clamp(r.top + 20, imageRect.height),
                                        );
                                        break;
                                      case 3: // bottomRight
                                        r = Rect.fromLTRB(
                                          r.left,
                                          r.top,
                                          (r.right + details.delta.dx).clamp(r.left + 20, imageRect.width),
                                          (r.bottom + details.delta.dy).clamp(r.top + 20, imageRect.height),
                                        );
                                        break;
                                    }
                                    region = r;
                                  }
                                });
                              },
                              onPanEnd: (_) => activeHandle = null,
                              onPanStart: (details) {
                                final localPos = details.localPosition;
                                final handles = _handles(region.shift(imageRect.topLeft), 40);
                                for (int i = 0; i < handles.length; i++) {
                                  if (handles[i].contains(localPos)) {
                                    activeHandle = i;
                                    return;
                                  }
                                }
                                activeHandle = null; // move mode
                              },
                              child: CustomPaint(
                                // vẽ region đã shift sang vị trí ảnh trong container
                                painter: RectPainter(region.shift(imageRect.topLeft)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Column(
                spacing: 10.h,
                children: [
                  Container(
                    padding: EdgeInsets.all(15.sp),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.getBlueColor(context).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      S.of(context)!.motion_detection_area_tip,
                      textAlign: TextAlign.justify,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(fontSize: 14.sp, color: AppTheme.getTextColor(context)),
                    ),
                  ),
                  CustomBottom(
                    vertical: 0.h,
                    onPressed: () {
                      final boxW = context.size!.width;
                      final boxH = 280.h; // đúng với bạn đang set
                      final imageRect = _computeImageRect(boxW, boxH);

                      // 2) convert region (đang là toạ độ tuyệt đối) -> %
                      final x = ((region.left - imageRect.left) / imageRect.width * 100).round();
                      final y = ((region.top - imageRect.top) / imageRect.height * 100).round();
                      final xlen = (region.width / imageRect.width * 100).round();
                      final ylen = (region.height / imageRect.height * 100).round();

                      // 3) build payload đúng format Tuya
                      final payload = {
                        '169': {
                          'num': 1,
                          'region0': {'x': x, 'y': y, 'xlen': xlen, 'ylen': ylen},
                        },
                      };

                      // 4) bắn event
                      context.read<TuyaCameraBloc>().add(
                        SetDpJsonValueEvent(deviceId: widget.device.devId, dps: payload),
                      );

                      Navigator.pop(context, true); // quay về & cho parent refresh
                    },
                    title: "${S.of(context)!.save} ${S.of(context)!.setup}",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RectPainter extends CustomPainter {
  final Rect rect;
  RectPainter(this.rect);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.red.withOpacity(0.3)
          ..style = PaintingStyle.fill;

    canvas.drawRect(rect, paint);

    final border =
        Paint()
          ..color = Colors.red
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    canvas.drawRect(rect, border);

    final handlePaint =
        Paint()
          ..color = Colors.red[900]!
          ..style = PaintingStyle.fill;

    for (var h in _handles(rect, 12)) {
      canvas.drawRect(h, handlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant RectPainter oldDelegate) {
    return oldDelegate.rect != rect;
  }
}
