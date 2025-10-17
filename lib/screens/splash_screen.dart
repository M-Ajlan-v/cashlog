import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui' as ui;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // You can replace this with the exact color from your logo
  // To find the exact color, you can use an image editor or color picker tool
  final Color logoBackgroundColor = Color(0xFF1A237E); // Example color, replace with your logo's background color
  
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;
    
    // Calculate logo size based on screen dimensions
    // Using 80% of the screen width for the logo (increased from 60%)
    final logoSize = screenWidth * 0.8;
    
    return Scaffold(
      backgroundColor: logoBackgroundColor,
      body: Stack(
        children: [
          // Centered logo
          Center(
            child: Image.asset(
              'assets/logo1.png',
              width: logoSize,
              height: logoSize,
              fit: BoxFit.contain,
            ),
          ),
          // Text over the logo
          Positioned(
            top: MediaQuery.of(context).size.height * 0.62, // Position at 45% from the top
            left: 0,
            right: 0,
            child: Text(
              'YOUR POCKET ACCOUNTANT',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          // Bottom text
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Text(
              'Developed by WidgetGrid – a project by Ajlan.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
