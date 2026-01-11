import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceItem extends StatefulWidget {
  final TuyaCameraEntity device;
  final bool isInRoom;
  final bool isLoading;
  final Function(TuyaCameraEntity) onAddDevice;

  const DeviceItem({
    super.key,
    required this.device,
    required this.onAddDevice,
    required this.isInRoom,
    this.isLoading = false,
  });

  @override
  State<DeviceItem> createState() => _DeviceItemState();
}

class _DeviceItemState extends State<DeviceItem> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child:
                widget.isLoading
                    ? SizedBox(
                      width: 24.sp,
                      height: 24.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(widget.isInRoom ? Colors.red : Colors.green),
                      ),
                    )
                    : IconButton(
                      onPressed: () => widget.onAddDevice(widget.device),
                      icon: Icon(
                        widget.isInRoom ? Icons.remove_circle : Icons.add_circle,
                        color: widget.isInRoom ? Colors.red : Colors.green,
                      ),
                    ),
          ),
          Image.network(
            widget.device.iconUrl,
            width: 64.sp,
            height: 64.sp,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.videocam, size: 64.sp, color: Colors.black);
            },
          ),
        ],
      ),
      title: Text(widget.device.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
      subtitle: Text(
        widget.device.isOnline ? 'Online' : 'Offline',
        style: TextStyle(color: widget.device.isOnline ? Colors.green : Colors.grey),
      ),
    );
  }
}
