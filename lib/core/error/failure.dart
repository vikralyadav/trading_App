import 'package:equatable/equatable.dart';

/// Anything that can go wrong in a use case, expressed in domain language.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// The request was well formed but the user is not allowed to do it
/// (not enough cash, not enough shares, bad quantity).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// The feed has no price for the instrument, so an order cannot be priced.
class MarketDataFailure extends Failure {
  const MarketDataFailure(super.message);
}

/// Reading from or writing to local storage failed.
class StorageFailure extends Failure {
  const StorageFailure(super.message);
}
