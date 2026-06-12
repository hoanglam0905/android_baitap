import 'package:flutter/material.dart';

class AppConstants {
  // UI Colors
  static const Color iconColor = Color(0xFF130160);
  static const Color buttonColor = Color(0xFFFF9228);
  static const Color backgroundColor = Color(0xFFE5E5E5);
  static const Color itemColor = Color(0xFFFFFFFF);

  // Border Radius
  static const double borderRadius = 12.0;

  // Logo URL for UTC2
  static const String logoUrl = 'https://upload.wikimedia.org/wikipedia/vi/8/82/Logo-utc.png';

  // SMTP Gmail settings for sending automatic emails.
  // IMPORTANT: For security, DO NOT hardcode sensitive credentials.
  // Users must replace these with their own Gmail address and App Password.
  static const String smtpHost = 'smtp.gmail.com';
  static const int smtpPort = 587;
  
  // TO CUSTOMIZE: Change these to your actual credentials for testing.
  static const String smtpUsername = 'test.utc2.app@gmail.com';
  // Use a Gmail app password (16 characters, no spaces) instead of the actual password.
  static const String smtpPassword = 'your_gmail_app_password_here';
}
