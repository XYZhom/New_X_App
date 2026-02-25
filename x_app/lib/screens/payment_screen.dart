import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/account.dart';
import '../models/payment.dart';

class PaymentScreen extends StatefulWidget {
  final String bankName;
  const PaymentScreen({super.key, required this.bankName});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Account? _selectedAccount;
  final _amountController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  bool _saveCard = false;
  final _formKey = GlobalKey<FormState>();

  // Цвета для разных банков (для иконки)
  Color _getBankColor() {
    switch (widget.bankName) {
      case 'Сбер':
        return Colors.green;
      case 'ВТБ':
        return Colors.blue;
      case 'Альфа-банк':
        return Colors.red;
      case 'Тинькофф':
        return Colors.yellow.shade700;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final accounts = data.accounts;

    return Scaffold(
      appBar: AppBar(
        title: Text('Оплата через ${widget.bankName}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Иконка банка
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance,
                      size: 64,
                      color: _getBankColor(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.bankName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Выбор счета
              DropdownButtonFormField<Account>(
                decoration: const InputDecoration(labelText: 'Выберите счет'),
                value: _selectedAccount,
                items: accounts.map((account) {
                  return DropdownMenuItem(
                    value: account,
                    child: Text('${account.type == 'heating' ? 'Отопление' : 'ГВС'} - ${account.accountNumber}'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedAccount = value),
                validator: (value) => value == null ? 'Выберите счет' : null,
              ),
              const SizedBox(height: 16),

              // Сумма
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Сумма (₽)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Введите сумму';
                  if (double.tryParse(value) == null) return 'Введите число';
                  if (double.parse(value) <= 0) return 'Сумма должна быть больше 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Номер карты
              TextFormField(
                controller: _cardNumberController,
                decoration: const InputDecoration(
                  labelText: 'Номер карты',
                  hintText: '1234 5678 9012 3456',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Введите номер карты';
                  if (value.replaceAll(' ', '').length < 16) return 'Неверный номер карты';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Срок действия и CVV в одной строке
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryController,
                      decoration: const InputDecoration(
                        labelText: 'Срок действия',
                        hintText: 'MM/ГГ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Введите срок';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _cvvController,
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        hintText: '123',
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Введите CVV';
                        if (value.length < 3) return 'Неверный CVV';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Чекбокс "Запомнить карту"
              CheckboxListTile(
                title: const Text('Запомнить карту для следующих платежей'),
                value: _saveCard,
                onChanged: (value) => setState(() => _saveCard = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 24),

              // Кнопка оплаты
              ElevatedButton(
                onPressed: _processPayment,
                child: const Text('Оплатить'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      final amount = double.parse(_amountController.text);
      final data = Provider.of<DataProvider>(context, listen: false);

      // Имитация сохранения карты (ничего не делаем, просто показываем уведомление)
      if (_saveCard) {
        print('Карта сохранена (имитация)');
      }

      final payment = Payment(
        accountId: _selectedAccount!.id!,
        amount: amount,
        date: DateTime.now(),
        bank: widget.bankName,
      );
      await data.addPayment(payment);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Оплата через ${widget.bankName} выполнена успешно')),
      );
    }
  }
}