part of 'ticket_bloc.dart';

enum TicketStatus { editing, submitting, success, failure }

class TicketState extends Equatable {
  const TicketState({
    required this.symbol,
    required this.side,
    this.quantityText = '',
    this.quantity,
    this.quote,
    this.availableCash = Money.zero,
    this.quantityHeld = 0,
    this.status = TicketStatus.editing,
    this.validationError,
    this.submitError,
    this.placedOrder,
  });

  final String symbol;
  final OrderSide side;
  final String quantityText;

  /// Non-null only when [quantityText] parses to a legal share count.
  final int? quantity;

  final Quote? quote;
  final Money availableCash;
  final int quantityHeld;
  final TicketStatus status;

  /// Shown under the quantity field while typing.
  final String? validationError;

  /// Shown after a rejected submit.
  final String? submitError;

  final TradeOrder? placedOrder;

  Money get lastTradedPrice => quote?.lastTradedPrice ?? Money.zero;

  /// Projected value at the current LTP. The executed value may differ by one
  /// tick, which is exactly how a market order behaves.
  Money get orderValue =>
      quantity == null ? Money.zero : lastTradedPrice * quantity!;

  bool get isSubmitting => status == TicketStatus.submitting;

  bool get canSubmit =>
      status != TicketStatus.submitting &&
      quantity != null &&
      validationError == null &&
      quote != null;

  TicketState copyWith({
    String? symbol,
    OrderSide? side,
    String? quantityText,
    int? quantity,
    bool clearQuantity = false,
    Quote? quote,
    Money? availableCash,
    int? quantityHeld,
    TicketStatus? status,
    String? validationError,
    bool clearValidationError = false,
    String? submitError,
    bool clearSubmitError = false,
    TradeOrder? placedOrder,
  }) {
    return TicketState(
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      quantityText: quantityText ?? this.quantityText,
      quantity: clearQuantity ? null : (quantity ?? this.quantity),
      quote: quote ?? this.quote,
      availableCash: availableCash ?? this.availableCash,
      quantityHeld: quantityHeld ?? this.quantityHeld,
      status: status ?? this.status,
      validationError:
          clearValidationError ? null : (validationError ?? this.validationError),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      placedOrder: placedOrder ?? this.placedOrder,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        symbol,
        side,
        quantityText,
        quantity,
        quote,
        availableCash,
        quantityHeld,
        status,
        validationError,
        submitError,
        placedOrder,
      ];
}
