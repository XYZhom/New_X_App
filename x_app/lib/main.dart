import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iks_fokino_app/providers/auth_provider.dart';
import 'package:iks_fokino_app/providers/data_provider.dart';
import 'package:iks_fokino_app/screens/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Инициализация для настольных платформ
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  await initializeDateFormatting('ru_RU', null);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
      ],
      child: MaterialApp(
        title: 'ИКС - Фокино',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: SplashScreen(),
      ),
    );
  }
}