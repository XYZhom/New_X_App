import 'package:flutter/material.dart';
import '../models/account.dart';
import '../models/payment.dart';
import '../models/complaint.dart';
import '../database/database_helper.dart';

class DataProvider extends ChangeNotifier {
  List<Account> _accounts = [];
  List<Payment> _payments = [];
  List<Complaint> _complaints = [];

  List<Account> get accounts => _accounts;
  List<Payment> get payments => _payments;
  List<Complaint> get complaints => _complaints;

  final DatabaseHelper _db = DatabaseHelper();

  Future<void> loadUserData(int userId) async {
  try {
    _accounts = await _db.getAccountsForUser(userId);
    _payments = [];
    for (var acc in _accounts) {
      _payments.addAll(await _db.getPaymentsForAccount(acc.id!));
    }
    _complaints = await _db.getComplaintsForUser(userId);
    notifyListeners();
  } catch (e) {
    print('Ошибка загрузки данных: $e');
  }
}

  Future<void> addPayment(Payment payment) async {
    await _db.insertPayment(payment);
    _payments.add(payment);
    // Обновим баланс счета (уменьшим)
    final account = _accounts.firstWhere((a) => a.id == payment.accountId);
    account.balance -= payment.amount;
    await _db.updateAccount(account);
    notifyListeners();
  }

  Future<void> addComplaint(Complaint complaint) async {
    await _db.insertComplaint(complaint);
    _complaints.add(complaint);
    notifyListeners();
  }

  // Для демо можно добавить тестовые данные
  Future<void> initDemoData(int userId) async {
    // Очистка? Но для простоты будем добавлять, если нет
    final existing = await _db.getAccountsForUser(userId);
    if (existing.isEmpty) {
      // Создаем два счета: отопление и ГВС
      final acc1 = Account(
        userId: userId,
        accountNumber: '1234567890',
        type: 'heating',
        balance: 2500.50,
        consumption: 1.5, // Гкал
        lastReading: 125.5,
      );
      final acc2 = Account(
        userId: userId,
        accountNumber: '0987654321',
        type: 'hot_water',
        balance: 1200.00,
        consumption: 8.2, // м3
        lastReading: 342.1,
      );
      final id1 = await _db.insertAccount(acc1);
      final id2 = await _db.insertAccount(acc2);
      acc1.id = id1;
      acc2.id = id2;
      _accounts = [acc1, acc2];

      // Несколько тестовых платежей
      final now = DateTime.now();
      await _db.insertPayment(Payment(
        accountId: id1,
        amount: 1500.0,
        date: now.subtract(Duration(days: 30)),
        bank: 'Сбер',
      ));
      await _db.insertPayment(Payment(
        accountId: id2,
        amount: 800.0,
        date: now.subtract(Duration(days: 15)),
        bank: 'Тинькофф',
      ));
      // Жалоба для примера
      await _db.insertComplaint(Complaint(
        userId: userId,
        title: 'Нет горячей воды',
        description: 'С утра нет горячей воды, когда починят?',
        status: 'pending',
        date: now.subtract(Duration(days: 2)),
      ));
      await loadUserData(userId);
    }
  }
}