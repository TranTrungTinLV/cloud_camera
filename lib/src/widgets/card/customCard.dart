import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/videos/domain/entities/video_entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardCustom extends StatelessWidget {
  const CardCustom({
    super.key,
    required this.title,
    required this.description,
    required this.labelRight,
    this.description2,
    this.img,
    this.iconCamera,
    this.alignment,
    this.width,
    this.direction,
    this.height,
    this.embedded = false,
    this.customImage,
  });

  final String? title;
  final DitectionEnum? direction;
  final String? description;
  final String? description2;
  final Widget labelRight;
  final Alignment? alignment;
  final double? width;
  final double? height;
  final dynamic img;
  final String? iconCamera;
  final bool embedded;
  final Widget? customImage;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.sp),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), color: Theme.of(context).cardColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              spacing: 10.sp,
              children: [
                labelRight,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (direction != null)
                        Row(
                          spacing: 5.sp,
                          children: [
                            Column(children: [Icon(iconForDetection(direction!))]),
                            Container(
                              padding: EdgeInsets.all(8.sp),
                              decoration: BoxDecoration(
                                color: colorForDetection(direction ?? DitectionEnum.unknown, context),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child: Text(
                                direction!.name,
                                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w800,
                                  color:
                                      direction == DitectionEnum.human
                                          ? AppTheme.lightSecondaryColor
                                          : direction == DitectionEnum.motion
                                          ? AppTheme.lightSecondButtonColor
                                          : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),

                      if (description != null)
                        Text(
                          description!,
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(fontSize: 16.sp, color: AppTheme.lightTextSecondaryColor),
                        ),

                      if (title != null)
                        SizedBox(
                          width: 300.w,
                          child: Text(
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            title!,
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(fontSize: 16.sp, color: AppTheme.getTextColor(context)),
                          ),
                        ),

                      if (description2?.isNotEmpty ?? false)
                        SizedBox(
                          child: Text(
                            description2!,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14.sp),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.sp),
          if (img.toString().isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: SizedBox(
                width: width ?? 110.w,
                height: height ?? 60.h,
                child:
                    customImage != null
                        ? FittedBox(fit: BoxFit.cover, child: customImage)
                        : Image(
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.high,
                          image:
                              img is ImageProvider
                                  ? img as ImageProvider
                                  : (img != null && img.toString().startsWith('http')
                                          ? NetworkImage(img)
                                          : AssetImage(img ?? 'assets/images/video.png'))
                                      as ImageProvider,
                        ),
              ),
            ),
        ],
      ),
    );
  }
}
