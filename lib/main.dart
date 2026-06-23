import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import View Models
import 'view_models/attendance_view_model.dart';
import 'view_models/employee_view_model.dart'; 
import 'view_models/holiday_view_model.dart';  
import 'view_models/report_view_model.dart';

// Import Views
import 'views/home_view.dart';
import 'views/holiday_list_view.dart';
import 'views/employee_list_view.dart';
import 'views/profile_view.dart';
import 'views/report_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AttendanceViewModel()),
        ChangeNotifierProvider(create: (_) => EmployeeViewModel()),
        ChangeNotifierProvider(create: (_) => HolidayViewModel()),
        ChangeNotifierProvider(create: (_) => ReportViewModel()),
      ],
      child: MaterialApp(
        title: 'Absensi Kepegawaian',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const MainNavigation(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeView(),
    const EmployeeListView(),
    const HolidayListView(),
    const ReportView(),
    const ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0 || _selectedIndex == 4 
          ? AppBar(title: Text(_selectedIndex == 0 ? 'Home' : 'Profil Karyawan')) 
          : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Karyawan'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Libur'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Report'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}