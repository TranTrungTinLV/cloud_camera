abstract class UpdateNameState {}

class UpdateNameInitial extends UpdateNameState {}

class UpdateNameLoading extends UpdateNameState {}

class UpdateNameSuccess extends UpdateNameState {}

class UpdateNameFailure extends UpdateNameState {
  final String message;
  UpdateNameFailure(this.message);
}
