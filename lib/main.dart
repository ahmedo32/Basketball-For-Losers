import 'package:material_ui/material_ui.dart';
import 'pages/home_page.dart';

void main() {
  runApp(MyBasketballRPG());
}

class MyBasketballRPG extends StatelessWidget {
  const MyBasketballRPG({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basketball for Losers',
      theme: ThemeData(
        primaryColor: Color(0xFFF57C00),
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: Color(0xFF1A1A1A),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF2C2C2C),
          elevation: 8,
          shadowColor: Color(0xFF000000),
        ),
        cardTheme: CardThemeData(
          color: Color(0xFF2C2C2C),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFF57C00),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 6,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          displayMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF57C00),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFFE0E0E0),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFFB0B0B0),
          ),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
