/*
 * Widget chỉnh sửa vùng phát hiện (Detection Zone Editor)
 *
 * Chức năng:
 * - Hiển thị khung hình camera và cho phép người dùng vẽ đa giác vùng phát hiện
 * - Hiển thị đa giác với màu cam trong suốt và viền cam đậm
 * - Hiển thị các điểm có thể kéo thả để thay đổi hình dạng đa giác
 * - Hiển thị trạng thái loading khi đang tải dữ liệu
 *
 * Cách hoạt động:
 * - Nhận danh sách các điểm (points) từ màn hình chính
 * - Sử dụng PolygonPainter để vẽ đa giác dựa trên các điểm
 * - Sử dụng DraggablePointWidget để hiển thị và xử lý các điểm có thể kéo thả
 * - Khi người dùng kéo một điểm, gọi callback onPointUpdated để cập nhật vị trí điểm
 */

// Widget for editing detection zone
import 'package:camera_app/src/features/camera_settings/presentation/widgets/painter_detection_zone/draggable_point_widget.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/painter_detection_zone/polygon_painter_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DetectionZoneEditor extends StatelessWidget {
  final List<Offset> points;
  final bool showTargetFrame;
  final Function(int, Offset) onPointUpdated;
  final bool isLoading;

  const DetectionZoneEditor({
    super.key,
    required this.points,
    required this.showTargetFrame,
    required this.onPointUpdated,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 252.h,
      padding: EdgeInsets.all(0),
      child: Stack(
        children: [
          // Container hiển thị hình ảnh camera
          Container(
            width: double.infinity,
            height: 252.h,
            decoration: BoxDecoration(
              image: DecorationImage(fit: BoxFit.cover, image: AssetImage('assets/images/video.png')),
            ),
          ),

          // Hiển thị đa giác khi switch bật
          if (showTargetFrame) CustomPaint(painter: PolygonPainter(points), size: Size(double.infinity, 252.h)),

          // Hiển thị các điểm kéo thả khi switch bật
          if (showTargetFrame)
            ...points.asMap().entries.map(
              (entry) => DraggablePointWidget(point: entry.value, index: entry.key, onPointDragged: onPointUpdated),
            ),

          // Hiển thị loading
          if (isLoading)
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.3), child: Center(child: CircularProgressIndicator())),
            ),
        ],
      ),
    );
  }
}
