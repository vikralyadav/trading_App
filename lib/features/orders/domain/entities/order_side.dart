enum OrderSide {
  buy('BUY'),
  sell('SELL');

  const OrderSide(this.label);

  final String label;

  bool get isBuy => this == OrderSide.buy;

  static OrderSide fromName(String? name) =>
      name == OrderSide.sell.name ? OrderSide.sell : OrderSide.buy;
}
