class Account {
  int? id;
  int userId;
  String accountNumber;
  String type; 
  double balance;
  double consumption; 
  double lastReading; 

  Account({
    this.id,
    required this.userId,
    required this.accountNumber,
    required this.type,
    required this.balance,
    required this.consumption,
    required this.lastReading,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'account_number': accountNumber,
      'type': type,
      'balance': balance,
      'consumption': consumption,
      'last_reading': lastReading,
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'],
      userId: map['user_id'],
      accountNumber: map['account_number'],
      type: map['type'],
      balance: map['balance'],
      consumption: map['consumption'],
      lastReading: map['last_reading'],
    );
  }
}