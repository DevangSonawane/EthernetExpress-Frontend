import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const ITechSeedCRM());
}

class ITechSeedCRM extends StatelessWidget {
  const ITechSeedCRM({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iTechSeed CRM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3:
            false, // IMPORTANT: Disable Material 3 to stop purple accent
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.grey[100],

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue, // Your primary color
          primary: Colors.black,
          secondary: Colors.black,
          background: Colors.grey[100]!,
          surface: Colors.white,
        ),

        // AppBar Theme
        appBarTheme: const AppBarTheme(
          color: Colors.black,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
        ),

        // TextField / Input Theme
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[200],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.black),
          ),
        ),

        // Elevated Button Theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // Dropdown Theme
        dropdownMenuTheme: DropdownMenuThemeData(
          menuStyle: MenuStyle(
            backgroundColor: MaterialStateProperty.all(Colors.white),
          ),
        ),

        // TextButton Theme
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.black),
        ),
      ),
      home: LoginScreen(),
    );
  }
}
