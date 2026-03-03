import 'package:flutter/material.dart';

class BankPaymentButton extends StatelessWidget {
  final String bankName;
  final VoidCallback onTap;

  const BankPaymentButton({
    super.key,
    required this.bankName,
    required this.onTap,
  });

  Color _getBankColor() {
    switch (bankName) {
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
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 100,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/banks/${bankName.toLowerCase()}.png',
                width: 40,
                height: 40,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.account_balance, size: 40, color: _getBankColor());
                },
              ),
              const SizedBox(height: 4),
              Text(bankName, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}