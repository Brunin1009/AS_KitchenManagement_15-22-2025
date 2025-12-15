import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/product_viewmodel.dart';
import 'views/home_screen.dart';

void main() {
  runApp(const KitchenManagementApp());
}

class KitchenManagementApp extends StatelessWidget {
  const KitchenManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
      ],
      child: MaterialApp(
        title: 'Kitchen Manager',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFFDFBF7), // Cream
          primaryColor: const Color(0xFFD35400), // Terracotta
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFD35400),
            primary: const Color(0xFFD35400),
            secondary: const Color(0xFF7DCEA0), // Sage
            surface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
             iconTheme: IconThemeData(color: Color(0xFFD35400)),
             titleTextStyle: TextStyle(color: Color(0xFFD35400), fontSize: 22, fontWeight: FontWeight.bold),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFFD35400),
            foregroundColor: Colors.white,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD35400),
              foregroundColor: Colors.white,
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
