import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../providers/auth_provider.dart';
import '../models/account.dart';
import '../models/payment.dart';
import '../models/saved_card.dart';
import '../database/database_helper.dart';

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

  SavedCard? _savedCard;

  @override
  void initState() {
    super.initState();
    _loadSavedCard();
  }

  Future<void> _loadSavedCard() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.currentUser == null) return;
    final db = DatabaseHelper();
    final card = await db.getSavedCard(auth.currentUser!.id!, widget.bankName);
    if (card != null && mounted) {
      setState(() {
        _savedCard = card;
        _cardNumberController.text = card.cardNumber;
        _expiryController.text = card.expiry;
        _cvvController.text = card.cvv;
        _saveCard = true;
      });
    }
  }

  Future<void> _saveCardToDb() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.currentUser == null) return;
    final db = DatabaseHelper();
    final card = SavedCard(
      userId: auth.currentUser!.id!,
      bankName: widget.bankName,
      cardNumber: _cardNumberController.text,
      expiry: _expiryController.text,
      cvv: _cvvController.text,
    );
    if (_savedCard == null) {
      await db.insertSavedCard(card);
    } else {
      card.id = _savedCard!.id;
      await db.updateSavedCard(card);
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
             // Иконка БОЛЬШЕ НЕ ВСТАВЛЯЕТСЯ
              const SizedBox(height: 24),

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

              CheckboxListTile(
                title: const Text('Запомнить карту для следующих платежей'),
                value: _saveCard,
                onChanged: (value) => setState(() => _saveCard = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 24),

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

      try {
        if (_saveCard) {
          await _saveCardToDb();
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
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка при оплате: $e')),
        );
      }
    }
  }
}