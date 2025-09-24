import 'package:equatable/equatable.dart';

class Failure extends Equatable {
  final String? message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message]);
}

class NoInternetFailure extends Failure {
  const NoInternetFailure({String? message})
    : super(message ?? 'No internet connection');
}
