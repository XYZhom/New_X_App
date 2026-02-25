import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/account.dart';
import '../database/database_helper.dart';
import 'package:intl/intl.dart';

class AccountsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final accounts = data.accounts;

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: accounts.length,
      itemBuilder: (ctx, i) {
        final account = accounts[i];
        return Card(
          elevation: 4,
          margin: EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.type == 'heating' ? 'Отопление' : 'Горячее водоснабжение',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('Лицевой счёт: ${account.accountNumber}'),
                Text('Баланс: ${NumberFormat.currency(locale: 'ru', symbol: '₽').format(account.balance)}'),
                Text('Текущее потребление: ${account.consumption} ${account.type == 'heating' ? 'Гкал' : 'м³'}'),
                Text('Последние показания: ${account.lastReading}'),
                SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    // Имитация передачи показаний
                    _showReadingDialog(context, account);
                  },
                  child: Text('Передать показания'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReadingDialog(BuildContext context, Account account) {
    final readingController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Передать показания'),
        content: TextField(
          controller: readingController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Новые показания'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final newReading = double.tryParse(readingController.text);
              if (newReading != null && newReading > account.lastReading) {
                // Обновляем данные
                final data = Provider.of<DataProvider>(context, listen: false);
                // Находим аккаунт и обновляем
                final updatedAccount = Account(
                  id: account.id,
                  userId: account.userId,
                  accountNumber: account.accountNumber,
                  type: account.type,
                  balance: account.balance,
                  consumption: newReading - account.lastReading, // потребление = разница
                  lastReading: newReading,
                );
                // В реальном проекте нужно обновить в БД, для простоты просто обновим в провайдере
                // Но у нас нет метода обновления отдельного аккаунта в провайдере. Упростим:
                // Заменим в списке
                final index = data.accounts.indexWhere((a) => a.id == account.id);
                if (index != -1) {
                  data.accounts[index] = updatedAccount;
                  // Также нужно обновить в БД
                  DatabaseHelper().updateAccount(updatedAccount);
                  data.notifyListeners();
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Показания переданы')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Введите корректное число больше предыдущего')),
                );
              }
            },
            child: Text('Отправить'),
          ),
        ],
      ),
    );
  }
}