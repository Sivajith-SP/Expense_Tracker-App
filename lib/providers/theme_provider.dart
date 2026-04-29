import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class ThemeProvider extends ChangeNotifier{

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool  get isDarkMode => _themeMode == ThemeMode.dark;

  bool  get isSystemMode => _themeMode == ThemeMode.system;

  void setThemeMode(ThemeMode mode){
    _themeMode = mode;
    notifyListeners();
  }
}