import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/mall/presentation/bloc/mall_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MallScreen extends StatelessWidget {
  const MallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<MallBloc>(), child: const _MallView());
  }
}

class _MallView extends StatelessWidget {
  const _MallView();

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localization.mall_title), elevation: 0),
      body: BlocConsumer<MallBloc, MallState>(
        listener: (context, state) {
          if (state is MallError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          }
        },
        builder: (context, state) {
          if (state is MallLoading || state is MallOpening) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store, size: 80.sp, color: Theme.of(context).primaryColor),
                  SizedBox(height: 24.h),
                  Text(
                    localization.mall_welcome,
                    style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Nhấn vào nút bên dưới để mở cửa hàng',
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32.h),
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: () => context.read<MallBloc>().add(const OpenMall()),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: const Text('Mở Cửa Hàng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
