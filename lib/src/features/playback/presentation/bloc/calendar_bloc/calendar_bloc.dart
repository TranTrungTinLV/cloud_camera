import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/playback/domain/usecases/available_day_usecase.dart';
import 'package:equatable/equatable.dart';

part 'calendar_event.dart';
part 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final GetAvailableDaysUseCase getAvailableDays;

  CalendarBloc({required this.getAvailableDays}) : super(CalendarInitial()) {
    on<LoadAvailableDaysEvent>((event, emit) async {
      emit(CalendarLoading());
      try {
        final data = await getAvailableDays(event.devId, event.year, event.month);
        emit(CalendarLoaded(data.days.toSet()));
      } catch (e) {
        emit(CalendarError("Failed to load days: $e"));
      }
    });
  }
}
