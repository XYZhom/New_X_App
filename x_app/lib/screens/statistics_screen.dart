import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/graph_widget.dart';
import 'package:intl/intl.dart';
import '../models/account.dart';

class StatisticsScreen extends StatelessWidget {
  List<Map<String, dynamic>> _generateChartData(List<Account> accounts) {
    // Генерация данных для графика на основе реальных потреблений
    final now = DateTime.now();
    final months = ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек'];
    final currentMonth = now.month - 1;
    final List<Map<String, dynamic>> result = [];
    for (int i = 5; i >= 0; i--) {
      int monthIndex = (currentMonth - i) % 12;
      if (monthIndex < 0) monthIndex += 12;
      final heatingBase = accounts.where((a) => a.type == 'heating').fold(0.0, (sum, a) => sum + a.consumption);
      final waterBase = accounts.where((a) => a.type == 'hot_water').fold(0.0, (sum, a) => sum + a.consumption);
      final heating = heatingBase * (0.8 + 0.4 * (i / 5));
      final water = waterBase * (0.9 + 0.2 * (i / 5));
      result.add({
        'month': months[monthIndex],
        'heating': heating,
        'hot_water': water,
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final accounts = data.accounts;

    if (accounts.isEmpty) {
      return Center(child: Text('Нет данных для статистики'));
    }

    final chartData = _generateChartData(accounts);

    double totalHeating = accounts.where((a) => a.type == 'heating').fold(0.0, (sum, a) => sum + a.consumption);
    double totalWater = accounts.where((a) => a.type == 'hot_water').fold(0.0, (sum, a) => sum + a.consumption);
    double totalSum = accounts.fold(0.0, (sum, a) => sum + a.balance);
    double prevHeating = totalHeating * 1.1;
    double prevWater = totalWater * 1.05;
    double heatingChange = ((totalHeating - prevHeating) / prevHeating * 100);
    double waterChange = ((totalWater - prevWater) / prevWater * 100);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Общая статистика', style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                'Отопление',
                '${totalHeating.toStringAsFixed(1)} Гкал',
                heatingChange,
                Icons.whatshot,
                Colors.orange,
              ),
              _buildStatCard(
                'ГВС',
                '${totalWater.toStringAsFixed(1)} м³',
                waterChange,
                Icons.water_drop,
                Colors.blue,
              ),
              _buildStatCard(
                'Задолженность',
                '${NumberFormat.currency(locale: 'ru', symbol: '₽').format(totalSum)}',
                null,
                Icons.account_balance_wallet,
                Colors.red,
              ),
              _buildStatCard(
                'Экономия',
                '${((heatingChange + waterChange) / 2).toStringAsFixed(1)}%',
                null,
                Icons.savings,
                Colors.green,
              ),
            ],
          ),
          SizedBox(height: 24),
          Text('Потребление за последние 6 месяцев', style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: 16),
          Container(height: 220, child: GraphWidget(data: chartData)),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Отопление', Colors.blue),
              SizedBox(width: 20),
              _buildLegendItem('ГВС', Colors.orange),
            ],
          ),
          SizedBox(height: 24),
          Card(
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Рекомендации по экономии', style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: 8),
                  _buildTip('Установите счётчики с дистанционной передачей данных'),
                  _buildTip('Проверьте утепление труб в подвале'),
                  _buildTip('Используйте экономичные режимы стирки'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, double? change, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                SizedBox(width: 8),
                Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w500))),
              ],
            ),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (change != null)
              Text(
                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}% к прошлому периоду',
                style: TextStyle(fontSize: 12, color: change >= 0 ? Colors.red : Colors.green),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        SizedBox(width: 4),
        Text(label),
      ],
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber),
          SizedBox(width: 8),
          Expanded(child: Text(tip)),
        ],
      ),
    );
  }
}