import 'package:flutter/material.dart';

class BankPaymentButton extends StatelessWidget {
  final String bankName;
  final String iconPath;
  final VoidCallback onTap;

  const BankPaymentButton({
    required this.bankName,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 100,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Если иконки нет, можно использовать заглушку
              Icon(Icons.account_balance, size: 40, color: Colors.blue),
              SizedBox(height: 4),
              Text(bankName, style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}