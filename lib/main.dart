import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'order_page.dart';
import 'venue_page.dart';

void main() {
  runApp(const SinamotApp());
}

class SinamotApp extends StatelessWidget {
  const SinamotApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        primaryColor: const Color(0xFF914350),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  final dbHelper = DatabaseHelper();

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      OrderListPage(dbHelper: dbHelper),
      VenueListPage(dbHelper: dbHelper),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF914350),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "ORDERS"),
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: "VENUES"),
        ],
      ),
    );
  }
}