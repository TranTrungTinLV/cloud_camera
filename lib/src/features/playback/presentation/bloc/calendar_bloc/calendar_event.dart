part of 'calendar_bloc.dart';

sealed class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object> get props => [];
}

class LoadAvailableDaysEvent extends CalendarEvent {
  final String devId;
  final int year;
  final int month;

  const LoadAvailableDaysEvent({required this.devId, required this.year, required this.month});
}
