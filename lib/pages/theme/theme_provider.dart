import 'package:flutter/material.dart';
import 'package:schedule/pages/theme/theme.dart';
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
  ThemeData _themeData = lightTheme;
  ThemeData get themeData => _themeData;
  //ThemeMode _themeMode = ThemeMode.light;


  ThemeProvider() {
   _loadTheme();
  }

  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int themeIndex = prefs.getInt('theme_Setting') ?? 0;
    _themeData = (themeIndex == 1) ? darkTheme : lightTheme;
    notifyListeners();
  }



  Future<void> setTheme(int index) async {
    if (index == 0) {
      _themeData = lightTheme;
    } else {
      _themeData = darkTheme;
    }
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
