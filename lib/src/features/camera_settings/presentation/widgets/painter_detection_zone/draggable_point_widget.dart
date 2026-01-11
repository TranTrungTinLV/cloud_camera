/*
 * Widget điểm kéo thả (Draggable Point Widget)
 *
 * Chức năng:
 * - Hiển thị một điểm tròn có thể kéo thả trên màn hình
 * - Cho phép người dùng kéo thả điểm để thay đổi hình dạng vùng phát hiện
 * - Hiển thị số thứ tự của điểm bên trong hình tròn
 *
 * Cách hoạt động:
 * - Được định vị (Positioned) dựa trên tọa độ điểm được truyền vào
 * - Sử dụng GestureDetector để bắt sự kiện kéo thả (onPanUpdate)
 * - Khi người dùng kéo thả, tính toán vị trí mới và gọi callback onPointDragged
 * - Giới hạn vị trí điểm trong phạm vi màn hình camera (0 đến chiều rộng/cao màn hình)
 */

// Widget for draggable point
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DraggablePointWidget extends StatelessWidget {
  final Offset point;
  final int index;
  final Function(int, Offset) onPointDragged;

  const DraggablePointWidget({super.key, required this.point, required this.index, required this.onPointDragged});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: point.dx - 10,
      top: point.dy - 10,
      child: GestureDetector(
        onPanUpdate: (details) {
          // Cho phép kéo ra toàn bộ màn hình, không giới hạn bởi margin
          onPointDragged(
            index,
            Offset(
              (point.dx + details.delta.dx).clamp(0, MediaQuery.of(context).size.width),
              (point.dy + details.delta.dy).clamp(0, 252.h),
            ),
          );
        },
        child: Container(
          width: 20.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: Colors.orange,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Center(
            child: Text(
              '${index + 1}',
              style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
