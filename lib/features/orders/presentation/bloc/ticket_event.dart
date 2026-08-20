part of 'ticket_bloc.dart';

sealed class TicketEvent extends Equatable {
  const TicketEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class TicketStarted extends TicketEvent {
  const TicketStarted({required this.symbol, required this.side});

  final String symbol;
  final OrderSide side;

  @override
  List<Object?> get props => <Object?>[symbol, side];
}

class TicketSideChanged extends TicketEvent {
  const TicketSideChanged(this.side);

  final OrderSide side;

  @override
  List<Object?> get props => <Object?>[side];
}

class TicketQuantityChanged extends TicketEvent {
  const TicketQuantityChanged(this.text);

  final String text;

  @override
  List<Object?> get props => <Object?>[text];
}

class TicketSubmitted extends TicketEvent {
  const TicketSubmitted();
}

/// Emitted internally when the feed prints a new price for this symbol.
class _TicketQuoteChanged extends TicketEvent {
  const _TicketQuoteChanged(this.quote);

  final Quote quote;

  @override
  List<Object?> get props => <Object?>[quote];
}

/// Emitted internally when cash or holdings change under the open ticket.
class _TicketPortfolioChanged extends TicketEvent {
  const _TicketPortfolioChanged(this.portfolio);

  final Portfolio portfolio;

  @override
  List<Object?> get props => <Object?>[portfolio];
}
