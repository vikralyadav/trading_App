import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}


class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class MarketDataFailure extends Failure {
  const MarketDataFailure(super.message);
}


class StorageFailure extends Failure {
  const StorageFailure(super.message);
}
