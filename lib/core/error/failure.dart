import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable implements Exception {
  const Failure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class NoInternetFailure extends Failure {
  const NoInternetFailure()
      : super(
            'Cannot reach server. Check your internet connection and try again.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('The request timed out. Please try again.');
}

class BlockedFailure extends Failure {
  const BlockedFailure()
      : super(
            'Server is not available from this network or region. Try another connection.');
}

class ServerFailure extends Failure {
  const ServerFailure(
      [super.message = 'Server had a problem. Please try again shortly.']);
}

class RateLimitedFailure extends Failure {
  const RateLimitedFailure()
      : super('Too many requests. Please wait a minute and try again.');
}

class NotFoundFailure extends Failure {
  const NotFoundFailure()
      : super('We could not find what you were looking for.');
}

class UnknownFailure extends Failure {
  const UnknownFailure(
      [super.message = 'Something went wrong. Please try again.']);
}
