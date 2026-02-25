import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/payment.dart';
import '../models/account.dart';
import '../widgets/bank_payment_button.dart';
import 'payment_screen.dart'; // новый импорт
import 'package:intl/intl.dart';

class PaymentsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final payments = data.payments;
    final accounts = data.accounts;

    return Column(
      children: [
        Container(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              BankPaymentButton(
                bankName: 'Сбер',
                iconPath: 'assets/images/sber.png', // если есть иконка
                onTap: () => _openPaymentScreen(context, 'Сбер'),
              ),
              BankPaymentButton(
                bankName: 'ВТБ',
                iconPath: 'assets/images/vtb.png',
                onTap: () => _openPaymentScreen(context, 'ВТБ'),
              ),
              BankPaymentButton(
                bankName: 'Альфа-банк',
                iconPath: 'assets/images/alfa.png',
                onTap: () => _openPaymentScreen(context, 'Альфа-банк'),
              ),
              BankPaymentButton(
                bankName: 'Тинькофф',
                iconPath: 'assets/images/tinkoff.png',
                onTap: () => _openPaymentScreen(context, 'Тинькофф'),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            itemCount: payments.length,
            itemBuilder: (ctx, i) {
              final payment = payments[i];
              final account = accounts.firstWhere((a) => a.id == payment.accountId);
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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

  void _openPaymentScreen(BuildContext context, String bank) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(bankName: bank),
      ),
    );
  }
}