import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdvancedAudioVideoControls extends StatefulWidget {
  final String deviceId;
  final VoidCallback? onClose;

  const AdvancedAudioVideoControls({super.key, required this.deviceId, this.onClose});

  @override
  State<AdvancedAudioVideoControls> createState() => _AdvancedAudioVideoControlsState();
}

class _AdvancedAudioVideoControlsState extends State<AdvancedAudioVideoControls> {
  static const _methodChannel = MethodChannel('tuya_audio_talk_control');

  // State variables
  bool _isTwoWayTalkActive = false;
  bool _supportsSpeaker = false;
  int _currentAudioEffect = 0; // 0=NONE, 1=BOY, 2=UNCLE, 3=ROBOT, 4=GIRL
  int _currentVideoClarity = 2; // 2=SD, 4=HD, 8=Ultra HD
  String _currentClarityText = 'SD';

  bool _isIVAEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkTalkSupport();
    _getVideoClarity();
  }

  // ============= API CALLS =============
  Future<void> _checkTalkSupport() async {
    try {
      final result = await _methodChannel.invokeMethod('checkTalkSupport', {'devId': widget.deviceId});

      if (result != null && mounted) {
        setState(() {
          _supportsSpeaker = result['supportSpeaker'] ?? false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error checking talk support: $e');
    }
  }

  Future<void> _toggleTwoWayTalk() async {
    if (!_supportsSpeaker) {
      _showMessage('Thiết bị không hỗ trợ loa');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isTwoWayTalkActive) {
        await _methodChannel.invokeMethod('stopTwoWayTalk', {'devId': widget.deviceId});
        setState(() => _isTwoWayTalkActive = false);
        _showMessage(S.of(context)!.turn_off_talk);
      } else {
        await _methodChannel.invokeMethod('startTwoWayTalk', {'devId': widget.deviceId});
        setState(() => _isTwoWayTalkActive = true);
        _showMessage(S.of(context)!.turn_on_talk);
      }
    } catch (e) {
      _showMessage('Lỗi: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _setAudioEffect(int effectType, BuildContext context) async {
    try {
      await _methodChannel.invokeMethod('setAudioEffect', {'devId': widget.deviceId, 'effectType': effectType});

      setState(() => _currentAudioEffect = effectType);

      final effectName = _getAudioEffectName(effectType, context);
      _showMessage('${S.of(context)!.sound_effect_changed}: $effectName');
    } catch (e) {
      _showMessage('${S.of(context)!.sound_effect_error}: $e');
    }
  }

  String _getAudioEffectName(int type, BuildContext context) {
    final localization = S.of(context)!; // For future localization
    switch (type) {
      case 0:
        return localization.original;
      case 1:
        return localization.child_voice;
      case 2:
        return localization.old_man_voice;
      case 3:
        return 'Robot';
      case 4:
        return localization.female_voice;
      default:
        return localization.unknown;
    }
  }

  Future<void> _getVideoClarity() async {
    try {
      final result = await _methodChannel.invokeMethod('getVideoClarity', {'devId': widget.deviceId});

      if (result != null && mounted) {
        setState(() {
          _currentVideoClarity = result['clarity'] ?? 2;
          _currentClarityText = result['clarityText'] ?? 'SD';
        });
      }
    } catch (e) {
      debugPrint('❌ Error getting video clarity: $e');
    }
  }

  Future<void> _toggleIVA() async {
    try {
      await _methodChannel.invokeMethod('setEnableIVA', {'devId': widget.deviceId, 'enable': !_isIVAEnabled});

      setState(() => _isIVAEnabled = !_isIVAEnabled);
      _showMessage(_isIVAEnabled ? '${S.of(context)!.turn_on} IVA' : '${S.of(context)!.turn_off} IVA');
    } catch (e) {
      _showMessage('${S.of(context)!.error_title}: $e');
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
    }
  }

  // ============= UI BUILD =============
  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!; // For future localization

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20.r), topRight: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(localization.advanced_features, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
              IconButton(onPressed: widget.onClose ?? () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          SizedBox(height: 16.h),

          // Two-way Talk Section
          _buildSection(title: localization.two_way_talk, children: [_buildTwoWayTalkControl()]),
          // Audio Effects Section
          _buildSection(title: localization.sound_effect, children: [_buildAudioEffectsControl(context)]),

          // Advanced Features
          _buildSection(title: localization.other_features, children: [_buildFeatureRow()]),

          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: AppTheme.lightTextSecondaryColor),
        ),
        SizedBox(height: 8.h),
        ...children,
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildTwoWayTalkControl() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: (_supportsSpeaker && !_isLoading) ? _toggleTwoWayTalk : null,
            icon: Icon(_isTwoWayTalkActive ? Icons.mic_off : Icons.mic),
            label: Text(_isTwoWayTalkActive ? S.of(context)!.turn_off_talk : S.of(context)!.turn_on_talk),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isTwoWayTalkActive ? Colors.red : AppTheme.getPrimaryColor(context),
              foregroundColor: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        if (!_supportsSpeaker) Text(S.of(context)!.not_support, style: TextStyle(fontSize: 12.sp, color: Colors.red)),
      ],
    );
  }

  Widget _buildAudioEffectsControl(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < 5; i++)
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: ChoiceChip(
                label: Text(_getAudioEffectName(i, context)),
                selected: _currentAudioEffect == i,
                onSelected: (selected) {
                  if (selected) _setAudioEffect(i, context);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow() {
    return Row(
      children: [
        SizedBox(width: 8.w),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _toggleIVA,
            icon: Icon(_isIVAEnabled ? Icons.visibility : Icons.visibility_off),
            label: Text(_isIVAEnabled ? '${S.of(context)!.turn_off} IVA' : '${S.of(context)!.turn_on} IVA'),
          ),
        ),
      ],
    );
  }
}

// Helper function to show bottom sheet
void showAdvancedAudioVideoControls(BuildContext context, String deviceId) {
  showModalBottomSheet(
    sheetAnimationStyle: AnimationStyle(
      duration: const Duration(milliseconds: 1000), // Custom duration
      reverseDuration: const Duration(milliseconds: 500), // Custom reverse duration
      curve: Curves.easeInOutBack, // Custom animation curve
      reverseCurve: Curves.easeOut, // Custom reverse animation curve
    ),
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => AdvancedAudioVideoControls(deviceId: deviceId, onClose: () => Navigator.pop(context)),
  );
}
