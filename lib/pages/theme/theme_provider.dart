import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class ThemeProvider with ChangeNotifier{
//   ThemeData _themeData = lightTheme;
//   ThemeData get themeData => _themeData;
//   SharedPreferences prefs = await SharedPreferences.getInstance();

//   set themeData(ThemeData themeData){
//     _themeData = themeData;
//     notifyListeners();
//   }

//   void toggleMode(){
//     if (themeData == lightTheme){
//       themeData = darkTheme;
//       print('ye');
//     }
//     else{
//       themeData = lightTheme;
//     }
//   }
// }

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int themeIndex = prefs.getInt('theme_Setting') ?? 2;
    _themeMode = _themeModeFromIndex(themeIndex);
    notifyListeners();
  }

  ThemeMode _themeModeFromIndex(int index) {
    if (index == 1) {
      return ThemeMode.dark;
    }
    if (index == 2) {
      return ThemeMode.system;
    }
    return ThemeMode.light;
  }

  Future<void> setTheme(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_Setting', index);
    _themeMode = _themeModeFromIndex(index);
    notifyListeners();
  }

  // void toggleMode() {
  //   if (_themeData == lightTheme) {
  //     setTheme(2);
  //   } else {
  //     setTheme(1);
  //   }
  // }
}
