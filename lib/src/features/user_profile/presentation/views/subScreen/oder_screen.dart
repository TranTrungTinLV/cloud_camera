import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String? title;
  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    title = args?['title'];
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
          title: Text(title!, style: GoogleFonts.inter(fontSize: 20.sp, color: AppTheme.lightTextColor)),
          bottom: TabBar(
            labelPadding: EdgeInsets.symmetric(horizontal: 0.w),
            tabs: [
              Tab(text: localizations!.all),
              Tab(text: localizations.not_yet_pay),
              Tab(text: localizations.is_being_done),
              Tab(text: localizations.complete_title),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(child: Text(localizations.all_oders)),
            Center(child: Text(localizations.is_being_done)),
            Center(child: Text(localizations.order_in_progress)),
            Center(child: Text(localizations.order_complete)),
          ],
        ),
      ),
    );
  }
}
