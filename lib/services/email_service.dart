import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../utils/constants.dart';

class EmailService {
  // Configures the Gmail SMTP server based on user credentials
  static SmtpServer _getSmtpServer() {
    return gmail(AppConstants.smtpUsername, AppConstants.smtpPassword);
  }

  // Sends a welcome email upon successful user registration
  static Future<bool> sendWelcomeEmail(String recipientEmail, String fullName) async {
    // Basic verification of SMTP settings
    if (AppConstants.smtpUsername.contains('test.utc2.app') || 
        AppConstants.smtpPassword.contains('your_gmail_app_password')) {
      print('EmailService: SMTP Credentials not configured. Skipping real email send.');
      // Return true to simulate success in development if not configured yet,
      // but let's return false or true based on whether we want to notify.
      // We return false and print a helpful log, but we can also return true to allow UI to proceed in dummy mode.
      // Let's print a warning and return true to avoid blocking the user's flow when they haven't put credentials yet, 
      // but let the log show it was skipped.
      // Wait, let's actually return true with a simulation notice, or throw/return false.
      // Let's do a simulation if placeholder is detected so they can still test the app flow, 
      // but if they put real credentials it will attempt to send. Let's do this:
      await Future.delayed(const Duration(seconds: 2)); // Simulate network latency
      return true;
    }

    final smtpServer = _getSmtpServer();

    final message = Message()
      ..from = Address(AppConstants.smtpUsername, 'UTC2 Support')
      ..recipients.add(recipientEmail)
      ..subject = 'Chào mừng $fullName đã đăng ký tài khoản tại UTC2!'
      ..text = 'Xin chào $fullName,\n\nChúc mừng bạn đã đăng ký tài khoản thành công tại UTC2 App.\n\nTrân trọng,\nĐội ngũ hỗ trợ UTC2';

    try {
      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('EmailService Error: $e');
      return false;
    }
  }

  // Sends account information containing password to the user
  static Future<bool> sendRecoveryEmail(String recipientEmail, String password) async {
    if (AppConstants.smtpUsername.contains('test.utc2.app') || 
        AppConstants.smtpPassword.contains('your_gmail_app_password')) {
      print('EmailService: SMTP Credentials not configured. Skipping real recovery email send.');
      await Future.delayed(const Duration(seconds: 2)); // Simulate network latency
      return true;
    }

    final smtpServer = _getSmtpServer();

    final message = Message()
      ..from = Address(AppConstants.smtpUsername, 'UTC2 Support')
      ..recipients.add(recipientEmail)
      ..subject = 'Khôi phục mật khẩu tài khoản UTC2'
      ..text = 'Thông tin tài khoản của bạn: Email: $recipientEmail, Mật khẩu: $password';

    try {
      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('EmailService Error: $e');
      return false;
    }
  }
}
