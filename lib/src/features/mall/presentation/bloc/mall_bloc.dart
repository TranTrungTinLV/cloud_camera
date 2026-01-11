import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/mall/domain/entities/mall_info_entity.dart';
import 'package:camera_app/src/features/mall/domain/repositories/mall_repository.dart';
import 'package:flutter/foundation.dart';

part 'mall_event.dart';
part 'mall_state.dart';

/// Bloc for managing mall state
class MallBloc extends Bloc<MallEvent, MallState> {
  final MallRepository _repository;

  MallBloc({required MallRepository repository}) : _repository = repository, super(MallInitial()) {
    on<OpenMall>(_onOpenMall);
  }

  /// Handle OpenMall event - follows the correct flow:
  /// 1. requestMallEntrance() - query store information
  /// 2. getMallHomeUrl() - get store homepage URL
  /// 3. openMallWithUrl() - open the URL
  Future<void> _onOpenMall(OpenMall event, Emitter<MallState> emit) async {
    try {
      emit(MallLoading());

      // Step 1: Request Mall Entrance
      await _repository.requestMallEntrance();
      final url = await _repository.getMallHomeUrl();
      debugPrint('Mall Home URL: $url');
      // Step 3: Open Mall with URL
      await _repository.openMallWithUrl(url);
      debugPrint('Mall opened with URL: $url');
      emit(MallOpened());
    } catch (e) {
      emit(MallError(e.toString()));
    }
  }
}
