import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/payment.dart';
import '../models/account.dart';
import '../widgets/bank_payment_button.dart';
import 'package:intl/intl.dart';

class PaymentsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final payments = data.payments;
    final accounts = data.accounts;

    return Column(
      children: [
        // Список банков для оплаты
        Container(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              BankPaymentButton(
                bankName: 'Сбер',
                iconPath: 'assets/images/sber.png', // нужно добавить иконки
                onTap: () => _simulatePayment(context, accounts, 'Сбер'),
              ),
              BankPaymentButton(
                bankName: 'ВТБ',
                iconPath: 'assets/images/vtb.png',
                onTap: () => _simulatePayment(context, accounts, 'ВТБ'),
              ),
              BankPaymentButton(
                bankName: 'Альфа-банк',
                iconPath: 'assets/images/alfa.png',
                onTap: () => _simulatePayment(context, accounts, 'Альфа-банк'),
              ),
              BankPaymentButton(
                bankName: 'Тинькофф',
                iconPath: 'assets/images/tinkoff.png',
                onTap: () => _simulatePayment(context, accounts, 'Тинькофф'),
              ),
            ],
          ),
        ),
        Divider(),
        Expanded(
          child: ListView.builder(
            itemCount: payments.length,
            itemBuilder: (ctx, i) {
              final payment = payments[i];
              final account = accounts.firstWhere((a) => a.id == payment.accountId);
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  title: Text('${account.type == 'heating' ? 'Отопление' : 'ГВС'} - ${account.accountNumber}'),
                  subtitle: Text('${DateFormat.yMMMd('ru').format(payment.date)} • ${payment.bank}'),
                  trailing: Text('${NumberFormat.currency(locale: 'ru', symbol: '₽').format(payment.amount)}'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _simulatePayment(BuildContext context, List<Account> accounts, String bank) {
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Нет счетов для оплаты')),
      );
      return;
    }
    // Для простоты платим по первому счету фиксированную сумму
    final account = accounts.first;
    final amount = 500.0; // можно было бы выбрать сумму, но для имитации ок
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Оплата через $bank'),
        content: Text('Оплатить ${NumberFormat.currency(locale: 'ru', symbol: '₽').format(amount)} по счёту ${account.accountNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final data = Provider.of<DataProvider>(context, listen: false);
              final payment = Payment(
                accountId: account.id!,
                amount: amount,
                date: DateTime.now(),
                bank: bank,
              );
              data.addPayment(payment);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Оплата через $bank выполнена успешно')),
              );
            },
            child: Text('Оплатить'),
          ),
        ],
      ),
    );
  }
}