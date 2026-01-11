import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/data/datasources/tuya_camera_remote_datasource.dart';
import 'package:camera_app/src/features/tuya_camera/data/repositories/tuya_camera_repository_impl.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/update_camera_name_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_event.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_state.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceSetupSuccessScreen extends StatefulWidget {
  final String? iconUrl;
  final String? deviceId;
  final String? deviceName;

  const DeviceSetupSuccessScreen({super.key, required this.iconUrl, required this.deviceId, required this.deviceName});

  @override
  // ignore: library_private_types_in_public_api
  _DeviceSetupSuccessScreenState createState() => _DeviceSetupSuccessScreenState();
}

class _DeviceSetupSuccessScreenState extends State<DeviceSetupSuccessScreen> {
  String deviceName = '';
  List<String> selectedPurposes = [];
  final TextEditingController _nameController = TextEditingController();
  List<String> purposes = [];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localizations = S.of(context);
    if (purposes.isEmpty) {
      purposes = [
        localizations?.purpose_elderly_care ?? "",
        localizations?.purpose_baby_monitor ?? "",
        localizations?.purpose_pet_monitor ?? "",
        localizations?.purpose_home_security ?? "",
        localizations?.purpose_store_surveillance ?? "",
        localizations?.purpose_farm_security ?? "",
      ];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return BlocProvider(
      create:
          (_) => UpdateNameBloc(UpdateCameraNameUseCase(TuyaCameraRepositoryImpl(TuyaCameraRemoteDataSourceImpl()))),
      child: BlocListener<UpdateNameBloc, UpdateNameState>(
        listener: (context, state) {
          if (state is UpdateNameSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(localizations?.update_device_name_success ?? '')));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                // Navigate to home and remove all routes related to add_device flow
                Navigator.pushNamedAndRemoveUntil(context, '/bottomNavigation', (route) {
                  // Keep only the bottomNavigation route, remove everything else
                  return route.settings.name == '/bottomNavigation';
                });
              }
            });
          } else if (state is UpdateNameFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: localizations?.add_device_title ?? "",
            onBackPressed: () => Navigator.pop(context),
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0.w),
            child: Column(
              children: [
                // Device image
                Container(
                  margin: EdgeInsets.only(top: 10.h, bottom: 30.h),
                  decoration: BoxDecoration(color: Colors.transparent, shape: BoxShape.circle),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),

                      child: Image.network(
                        widget.iconUrl ?? "",
                        width: 80.w,
                        height: 80.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 80.w,
                            height: 80.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 5),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt, size: 24, color: Colors.grey[600]),
                                SizedBox(height: 4),
                                Text(
                                  S.of(context)!.device_name,
                                  style: TextStyle(fontSize: 8, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            width: 80.w,
                            height: 80.h,
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange)),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Success title
                Text(
                  widget.deviceName ?? "",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),

                SizedBox(height: 20.h),

                // Device name input
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    localizations?.device_name_empty ?? "",
                    style: TextStyle(fontSize: 14.sp, color: AppTheme.getTextColor(context)),
                  ),
                ),

                SizedBox(height: 8.h),

                TextField(
                  controller: _nameController,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.lightTextSecondaryColor),
                  onChanged: (value) {
                    setState(() {
                      deviceName = value;
                    });
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  ),
                ),

                SizedBox(height: 20.h),

                // Usage purpose
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    localizations?.where_to_place_device ?? "",
                    style: TextStyle(fontSize: 16, color: AppTheme.getTextColor(context)),
                  ),
                ),

                SizedBox(height: 16),

                // Purpose selection grid
                Expanded(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 3,
                    ),
                    itemCount: purposes.length,
                    itemBuilder: (context, index) {
                      final purpose = purposes[index];
                      final isSelected = selectedPurposes.contains(purpose);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedPurposes.remove(purpose);
                            } else {
                              selectedPurposes.add(purpose);
                            }
                            _nameController.text = purpose;
                            deviceName = purpose;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected ? Colors.orange : Colors.grey[400]!,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: isSelected ? Colors.orange.withOpacity(0.1) : Colors.white,
                          ),
                          child: Center(
                            child: Text(
                              purpose,
                              style: TextStyle(
                                color: isSelected ? Colors.orange[700] : Colors.grey[600],
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Continue button
              ],
            ),
          ),

          bottomNavigationBar: BlocBuilder<UpdateNameBloc, UpdateNameState>(
            builder: (context, state) {
              final newName = deviceName.trim();

              return CustomBottom(
                title: localizations?.cont ?? "",
                onPressed:
                    state is UpdateNameLoading
                        ? null
                        : () async {
                          if (newName.isNotEmpty) {
                            context.read<UpdateNameBloc>().add(UpdateNameRequested(widget.deviceId ?? "", newName));
                          } else {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                Navigator.pushNamedAndRemoveUntil(context, '/bottomNavigation', (route) => false);
                              }
                            });
                          }
                        },
                type: CustomButtonType.gradient,
              );
            },
          ),
        ),
      ),
    );
  }
}
