import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SliderShapeWidget extends StatefulWidget {
  /// Các giá trị DP hợp lệ theo schema, ví dụ [0,1,2] hoặc [0,1] hoặc [1,2]
  final List<int> levels;

  /// Giá trị DP hiện tại (vd 1)
  final int initialValue;

  /// Callback trả về giá trị DP sau khi chọn
  final ValueChanged<int>? onChanged;

  /// Nhãn hiển thị, nếu null sẽ dùng chính `levels.map(toString)`
  final List<String>? labels;

  const SliderShapeWidget({super.key, required this.levels, required this.initialValue, this.onChanged, this.labels});

  @override
  _SliderShapeWidgetState createState() => _SliderShapeWidgetState();
}

class _SliderShapeWidgetState extends State<SliderShapeWidget> {
  late List<int> _levels; // đã sort tăng dần
  late List<String> _labels; // cùng độ dài với _levels
  late int _index; // index trong _levels
  double thumbRadius = 14;
  double tickMarkRadius = 7.5;
  final activeColor = AppTheme.lightPrimaryColor;
  final inactiveColor = const Color(0xffD9D9D9);

  @override
  void initState() {
    super.initState();
    _initFromWidget();
  }

  @override
  void didUpdateWidget(covariant SliderShapeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levels != widget.levels ||
        oldWidget.initialValue != widget.initialValue ||
        oldWidget.labels != widget.labels) {
      _initFromWidget();
    }
  }

  void _initFromWidget() {
    // sort levels + dedup
    final set = {...widget.levels};
    _levels = set.toList()..sort();
    // labels
    if (widget.labels != null && widget.labels!.length == _levels.length) {
      _labels = widget.labels!;
    } else {
      _labels = _levels.map((e) => e.toString()).toList();
    }
    // map giá trị DP -> index gần nhất
    final idx = _levels.indexOf(widget.initialValue);
    _index = (idx >= 0) ? idx : _nearestIndex(widget.initialValue);
    setState(() {});
  }

  int _nearestIndex(int value) {
    if (_levels.isEmpty) return 0;
    int nearest = 0;
    int bestDiff = (value - _levels[0]).abs();
    for (int i = 1; i < _levels.length; i++) {
      final d = (value - _levels[i]).abs();
      if (d < bestDiff) {
        bestDiff = d;
        nearest = i;
      }
    }
    return nearest;
  }

  @override
  Widget build(BuildContext context) => SliderTheme(
    data: SliderThemeData(
      trackHeight: 7,

      /// Thumb
      thumbShape: RoundSliderThumbShape(disabledThumbRadius: thumbRadius, enabledThumbRadius: thumbRadius),
      rangeThumbShape: RoundRangeSliderThumbShape(disabledThumbRadius: thumbRadius, enabledThumbRadius: thumbRadius),

      /// Tick Mark
      tickMarkShape: RoundSliderTickMarkShape(tickMarkRadius: tickMarkRadius),

      /// Inactive
      inactiveTickMarkColor: inactiveColor,
      inactiveTrackColor: inactiveColor,

      /// Active
      thumbColor: activeColor,
      activeTrackColor: activeColor,
      activeTickMarkColor: activeColor,
    ),
    child: buildSlider(context),
  );

  Widget buildSlider(BuildContext context) {
    final localization = S.of(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final maxIndex = _levels.isNotEmpty ? _levels.length - 1 : 0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Slider(
          value: _index.toDouble(),
          min: 0,
          max: maxIndex.toDouble(),
          divisions: maxIndex > 0 ? maxIndex : 1,
          label: _labels[_index],
          onChanged: (value) {
            final newIndex = value.round().clamp(0, maxIndex);
            if (newIndex != _index) {
              setState(() => _index = newIndex);
              widget.onChanged?.call(_levels[_index]); // bắn giá trị DP
            }
          },
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_labels.length, (i) {
              final selectedColor = isDarkMode ? Colors.white : Colors.black;
              final unselectedColor = isDarkMode ? Colors.grey.shade300 : Colors.black.withOpacity(0.3);
              final isSelected = i <= _index;
              final color = isSelected ? selectedColor : unselectedColor;

              final label = _labels[i];
              final isFirst = i == 0;
              final isLast = i == _labels.length - 1;

              return Column(
                children: [
                  _buildLabel(label: label, color: color, width: 30),
                  Row(
                    children: [
                      Text(
                        isFirst
                            ? (localization?.low ?? '')
                            : isLast
                            ? (localization?.high ?? '')
                            : '',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel({required String label, required double width, required Color color}) => SizedBox(
    width: width,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold).copyWith(color: color),
    ),
  );
}

class Utils {
  static List<Widget> modelBuilder<M>(List<M> models, Widget Function(int index, M model) builder) =>
      models.asMap().map<int, Widget>((index, model) => MapEntry(index, builder(index, model))).values.toList();
}
