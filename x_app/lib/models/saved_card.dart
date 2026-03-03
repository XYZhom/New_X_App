class SavedCard {
  int? id;
  int userId;
  String bankName;
  String cardNumber;
  String expiry;
  String cvv;

  SavedCard({
    this.id,
    required this.userId,
    required this.bankName,
    required this.cardNumber,
    required this.expiry,
    required this.cvv,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'bank_name': bankName,
      'card_number': cardNumber,
      'expiry': expiry,
      'cvv': cvv,
    };
  }

  factory SavedCard.fromMap(Map<String, dynamic> map) {
    return SavedCard(
      id: map['id'],
      userId: map['user_id'],
      bankName: map['bank_name'],
      cardNumber: map['card_number'],
      expiry: map['expiry'],
      cvv: map['cvv'],
    );
  }
}