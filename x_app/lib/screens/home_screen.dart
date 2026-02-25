import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'accounts_screen.dart';
import 'payments_screen.dart';
import 'complaints_screen.dart';
import 'statistics_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    AccountsScreen(),
    PaymentsScreen(),
    ComplaintsScreen(),
    StatisticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final data = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('ИКС - Фокино'),
        actions: [
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacementNamed(context, '/login'); // но мы не используем named routes, можно просто пересоздать
              // В данном случае проще перезагрузить приложение, но для простоты:
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Счета'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Платежи'),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: 'Жалобы'),
          BottomNavigationBarItem(icon: Icon(Icons.insert_chart), label: 'Статистика'),
        ],
      ),
    );
  }
}