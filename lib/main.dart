import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/product_service.dart';
import 'views/product_list_view.dart';
void main() {
  // Set system UI overlay style for status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductService(),
      child: MaterialApp(
        title: 'Products',
        debugShowCheckedModeBanner: false,
        theme: _buildAppleTheme(),
        home: const ProductListView(),
      ),
    );
  }

  /// Apple-inspired theme with SF colors and typography
  ThemeData _buildAppleTheme() {
    return ThemeData(
      useMaterial3: false,

      // SF Color System
      primaryColor: const Color(0xFF007AFF), // SF Blue
      scaffoldBackgroundColor: const Color(0xFFF2F2F7), // SF Gray 6

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Color(0xFFF2F2F7),
        foregroundColor: Colors.black,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          color: Colors.black,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        shadowColor: Colors.black.withOpacity(0.04),
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: Color(0xFF007AFF),
        size: 22,
      ),

      // Text Theme - Apple-inspired typography
      textTheme: const TextTheme(
        // Large Title
        displayLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          color: Colors.black,
        ),
        // Title 1
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: Colors.black,
        ),
        // Title 2
        displaySmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: Colors.black,
        ),
        // Headline
        headlineMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: Colors.black,
        ),
        // Body
        bodyLarge: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.4,
          color: Colors.black,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.2,
          color: Colors.black,
        ),
        // Caption
        bodySmall: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: Color(0xFF8E8E93),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFF007AFF),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFFF3B30),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        labelStyle: const TextStyle(
          fontSize: 15,
          color: Color(0xFF8E8E93),
        ),
      ),

      // Color Scheme
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF007AFF), // SF Blue
        secondary: Color(0xFF34C759), // SF Green
        error: Color(0xFFFF3B30), // SF Red
        background: Color(0xFFF2F2F7), // SF Gray 6
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onError: Colors.white,
        onBackground: Colors.black,
        onSurface: Colors.black,
      ),
    );
  }
}
