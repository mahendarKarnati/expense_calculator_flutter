class Expense {
  final String name;
  final int quantity;
  final double price;

  Expense(this.name, this.quantity, this.price);

  double get total => quantity * price;

  Map<String, dynamic> toMap() => {
        'name': name,
        'quantity': quantity,
        'price': price,
      };

  static Expense fromMap(Map map) =>
      Expense(map['name'], map['quantity'], map['price']);
}
