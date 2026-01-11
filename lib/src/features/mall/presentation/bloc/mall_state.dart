part of 'mall_bloc.dart';

/// Base class for all mall states
sealed class MallState {}

/// Initial state
final class MallInitial extends MallState {}

/// Loading state
final class MallLoading extends MallState {}

/// Success state with mall info
final class MallLoaded extends MallState {
  final MallInfoEntity mallInfo;

  MallLoaded(this.mallInfo);
}

/// Error state
final class MallError extends MallState {
  final String message;

  MallError(this.message);
}

/// State when opening mall page
final class MallOpening extends MallState {}

/// State when mall has been opened successfully
final class MallOpened extends MallState {}
