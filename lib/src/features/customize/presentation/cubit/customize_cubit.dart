/// -------------------------------------------------------------------------
/// 📁 File: customize_cubit.dart
///
/// ✅ Mục đích:
/// Cubit quản lý trạng thái layout tùy chỉnh trên HomeScreen.
///
/// ✅ Flow tổng thể:
/// - Quản lý các trạng thái toggle (switches), layout grid/list và thứ tự widget.
/// - Phát thông báo state thay đổi mỗi khi user cập nhật layout.
/// -------------------------------------------------------------------------
import 'package:bloc/bloc.dart';

class CustomizeHomeLayOutState {
  final List<bool> switches;
  final bool isGrid;
  final List<String>? order; // NEW

  CustomizeHomeLayOutState({required this.switches, required this.isGrid, this.order});

  CustomizeHomeLayOutState copyWith({List<bool>? switches, bool? isGrid, List<String>? order}) {
    return CustomizeHomeLayOutState(
      switches: switches ?? this.switches,
      isGrid: isGrid ?? this.isGrid,
      order: order ?? this.order,
    );
  }
}

class CustomizeHomeLayOutCubit extends Cubit<CustomizeHomeLayOutState> {
  CustomizeHomeLayOutCubit()
    : super(
        CustomizeHomeLayOutState(
          switches: List.filled(4, true), // mặc định tất cả đều true
          isGrid: true,
          order: ['weather', 'status', 'videos'],
        ),
      );

  /// 👉 Hàm bật/tắt trạng thái của từng widget theo index tương ứng.
  void toggleSwitch(int index, bool value) {
    final updated = List<bool>.from(state.switches)..[index] = value;
    emit(state.copyWith(switches: updated));
  }

  /// 👉 Hàm chuyển đổi giữa hai chế độ hiển thị Grid và List.
  void toggleGrid(bool value) {
    emit(state.copyWith(isGrid: value));
  }

  /// 👉 Hàm thay đổi thứ tự các widget trên giao diện HomeScreen theo thao tác kéo thả.
  void reorderWidgets(int oldIndex, int newIndex) {
    final updated = List<String>.from(state.order ?? []);
    if (newIndex > oldIndex) newIndex -= 1;
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    emit(state.copyWith(order: updated));
  }
}
