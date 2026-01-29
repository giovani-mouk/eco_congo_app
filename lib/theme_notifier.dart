import 'package:flutter/material.dart';
import 'theme_provider.dart';

class ThemeNotifier extends ChangeNotifier {
  final ThemeProvider _themeProvider = ThemeProvider();
  
  bool get isDarkMode => _themeProvider.isDarkMode;
  
  void toggleTheme() {
    _themeProvider.toggleTheme();
    notifyListeners();
  }
}
