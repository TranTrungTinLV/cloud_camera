import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/features/cloud_storage/cloud_storage.dart';
import 'package:camera_app/src/features/cloud_storage/di/cloud_storage_injection.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Màn hình quản lý Cloud Storage và Local Storage cho camera
class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key, required this.device});

  /// Thiết bị camera cần quản lý storage
  final TuyaCameraEntity device;

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  int selectedTab = 0; // 0: Cloud Storage, 1: Local Storage

  late CloudStorageBloc _cloudStorageBloc;
  int? homeId;

  @override
  void initState() {
    super.initState();
    // Khởi tạo CloudStorageBloc
    _cloudStorageBloc = CloudStorageInjection.createBloc();
    _cloudStorageBloc.add(const StartListeningCloudStorageEventsEvent());

    // Lấy homeId từ TuyaCameraBloc
    context.read<TuyaCameraBloc>().add(const GetCurrentHomeIdEvent());

    debugPrint("📱 Storage Screen - Device ID: ${widget.device.devId}");
  }

  @override
  void dispose() {
    _cloudStorageBloc.close();

    super.dispose();
  }

  /// Mở trang mua Cloud Storage
  Future<void> _openPurchasePage() async {
    final l10n = S.of(context);

    if (homeId == null) {
      debugPrint("⚠️ homeId is null, waiting...");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n?.loading_home_info ?? "Loading home information...")));
      return;
    }

    _cloudStorageBloc.add(
      OpenPurchasePageEvent(deviceId: widget.device.devId, homeId: homeId!, language: 'zh', categoryCode: 'cloud'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return MultiBlocListener(
      listeners: [
        // Lắng nghe TuyaCameraBloc để lấy homeId
        BlocListener<TuyaCameraBloc, TuyaCameraState>(
          listener: (context, state) {
            final l10n = S.of(context);
            if (state is CurrentHomeIdLoaded) {
              setState(() {
                homeId = state.homeId;
              });
            } else if (state is NoHomeFound) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n?.home_not_found ?? "Home not found")));
            } else if (state is GetCurrentHomeIdError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("${l10n?.error_prefix ?? 'Error:'} ${state.message}")));
            }
          },
        ),
        // Lắng nghe CloudStorageBloc
        BlocListener<CloudStorageBloc, CloudStorageState>(
          bloc: _cloudStorageBloc,
          listener: (context, state) {
            final l10n = S.of(context);
            if (state is OpeningPurchasePage) {
            } else if (state is PurchasePageOpened) {
            } else if (state is PurchasePageError) {
              handleError(context, state.errorMessage);
            } else if (state is CloudStorageEventReceived) {}
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F5F5),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            l10n?.storage_screen_title ?? 'Storage',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
          ),
        ),
        body: Column(
          children: [
            // Tab selector
            StorageTabSelector(selectedTab: selectedTab, onTabSelected: (index) => setState(() => selectedTab = index)),
            const SizedBox(height: 20),

            // Content based on selected tab
            Expanded(
              child:
                  selectedTab == 0
                      ? CloudStorageContent(onAddPressed: _openPurchasePage)
                      : LocalStorageContent(
                        onAddPressed: () {
                          debugPrint(l10n?.sd_card_setup_guide ?? 'Show SD card setup guide');
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
