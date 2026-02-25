class Payment {
  int? id;
  int accountId;
  double amount;
  DateTime date;
  String bank; // 'Сбер', 'ВТБ', 'Альфа-банк', 'Тинькофф'

  Payment({
    this.id,
    required this.accountId,
    required this.amount,
    required this.date,
    required this.bank,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'account_id': accountId,
      'amount': amount,
      'date': date.toIso8601String(),
      'bank': bank,
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      accountId: map['account_id'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      bank: map['bank'],
    );
  }
}