
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Widget tùy chỉnh để hiển thị các mục cài đặt thời gian
class TimeSettingCard extends StatefulWidget {
  final String title;
  final String? img;
  final String? description;
  final IconData? icon;
  final Color? colorText;
  final Color? iconColor;
  final bool showCheckbox;
  final bool initialChecked;
  final Function(bool)? onCheckedChanged;
  final VoidCallback? onTap;
  final bool isCustomTimeCard; // Flag để xác định đây có phải là card custom time không

  const TimeSettingCard({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.colorText,
    this.iconColor,
    this.showCheckbox = false,
    this.initialChecked = false,
    this.onCheckedChanged,
    this.onTap,
    this.isCustomTimeCard = false,
    this.img,
  });

  @override
  // ignore: library_private_types_in_public_api
  _TimeSettingCardState createState() => _TimeSettingCardState();
}

class _TimeSettingCardState extends State<TimeSettingCard> {
  late bool isChecked;

  @override
  void initState() {
    super.initState();
    isChecked = widget.initialChecked;
  }

  @override
  void didUpdateWidget(TimeSettingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật isChecked khi initialChecked thay đổi
    if (oldWidget.initialChecked != widget.initialChecked) {
      setState(() {
        isChecked = widget.initialChecked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.sp, horizontal: 16.sp),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // !
                if (widget.icon != null)
                  Container(
                    height: 50.h,
                    alignment: Alignment.center,
                    width: 80.w,
                    padding: EdgeInsets.all(10.sp),
                    decoration: BoxDecoration(
                      color: widget.iconColor ?? Theme.of(context).colorScheme.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, color: Theme.of(context).colorScheme.onSecondary),
                  )
                else if (widget.img != null)
                  Container(
                    height: 50.h,
                    alignment: Alignment.center,
                    width: 80.w,
                    padding: EdgeInsets.all(10.sp),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        scale: 15,
                        fit: BoxFit.scaleDown,
                        image: AssetImage(widget.img!),
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),

                SizedBox(
                  width: 250.w,
                  child: Column(
                    spacing: 5.h,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp)),
                      if (widget.description?.isNotEmpty ?? true)
                        Text(
                          widget.description!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14.sp),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            widget.isCustomTimeCard
                // Trường hợp custom time card
                ? Padding(
                  padding: EdgeInsets.only(right: 0.w),
                  child: Icon(
                    Icons.arrow_forward,
                    color: isChecked
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                )
                // Trường hợp các card khác (evening mode, daytime mode)
                : (widget.showCheckbox
                    ? Checkbox(
                      value: widget.initialChecked,
                      activeColor: Theme.of(context).colorScheme.primary,
                      checkColor: Theme.of(context).colorScheme.onPrimary,
                      shape: CircleBorder(),
                      onChanged: (value) {
                        if (value != null && value && !widget.initialChecked) {
                          widget.onCheckedChanged?.call(true);
                        }
                      },
                    )
                    : Padding(
                      padding: EdgeInsets.only(right: 0.w),
                      child: Icon(Icons.arrow_forward, color: Theme.of(context).colorScheme.secondary),
                    )),
          ],
        ),
      ),
    );
  }
}
