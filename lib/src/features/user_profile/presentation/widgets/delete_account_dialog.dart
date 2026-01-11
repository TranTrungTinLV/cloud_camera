import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeleteAccountDialog extends StatefulWidget {
  final VoidCallback onConfirm;

  const DeleteAccountDialog({super.key, required this.onConfirm});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  int _countdown = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final deleteDate = now.add(const Duration(days: 7));
    final formattedDate =
        "${deleteDate.day.toString().padLeft(2, '0')}-${deleteDate.month.toString().padLeft(2, '0')}-${deleteDate.year} 00:00:00";
    final s = S.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: 150.h),
        child: Dialog(
          backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          child: Container(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Icon(Icons.close, size: 24.sp, color: Colors.red),
                    ),
                  ],
                ),

                // Title
                Text(
                  s?.delete_account_dialog_title ?? "Dear user",
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 16.h),

                // Warning message
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 15.sp, color: AppTheme.getTextColor(context), height: 1.4),
                    children: [
                      TextSpan(text: s?.delete_account_dialog_warning_part1 ?? 'If you confirm to '),
                      TextSpan(
                        text: s?.delete_account_dialog_warning_part2 ?? '"delete account"',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: s?.delete_account_dialog_warning_part3 ?? ', the account will be deleted on'),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // Delete date
                Text(
                  formattedDate,
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 16.h),

                // Additional info
                Text(
                  s?.delete_account_dialog_data_deletion ?? "Your personal data will be deleted accordingly.",
                  style: TextStyle(fontSize: 13.sp, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 12.h),

                Text(
                  s?.delete_account_dialog_withdraw ??
                      "If you don't want to delete account, please log in to the App before the above mentioned time to withdraw the request.",
                  style: TextStyle(fontSize: 13.sp, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 12.h),

                Text(
                  s?.delete_account_dialog_thanks ?? "Thanks for using our App.",
                  style: TextStyle(fontSize: 13.sp, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 32.h),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _countdown == 0 ? widget.onConfirm : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _countdown == 0 ? AppTheme.lightPrimaryColor : Colors.grey[300],
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                      elevation: 0,
                    ),
                    child: Text(
                      _countdown > 0
                          ? s?.continue_with_countdown(_countdown.toString()) ?? "Continue ($_countdown)"
                          : s?.continue_button ?? "Continue",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: _countdown == 0 ? Colors.white : Colors.grey[500],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
