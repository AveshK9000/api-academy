import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/course_data.dart';
import 'screens/academy_shell.dart';

class ApiAcademyApp extends StatelessWidget {
  const ApiAcademyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'API Academy',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF101018),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9B83F5), brightness: Brightness.dark, surface: const Color(0xFF1B1A27)),
      cardTheme: CardThemeData(color: const Color(0xFF1B1A27), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)), margin: EdgeInsets.zero),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF242333), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
    ),
    home: const AcademyShell(),
  );
}

class AcademyStore extends ChangeNotifier {
  Set<String> completed = {};
  Set<String> bookmarks = {};
  Mode mode = Mode.caveman;
  bool loaded = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    completed = (prefs.getStringList('v2.completed') ?? []).toSet();
    bookmarks = (prefs.getStringList('v2.bookmarks') ?? []).toSet();
    mode = Mode.values.firstWhere((m) => m.name == prefs.getString('v2.mode'), orElse: () => Mode.caveman);
    loaded = true;
    notifyListeners();
  }
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('v2.completed', completed.toList());
    await prefs.setStringList('v2.bookmarks', bookmarks.toList());
    await prefs.setString('v2.mode', mode.name);
  }
  Future<void> toggleComplete(String id) async {
    completed.contains(id) ? completed.remove(id) : completed.add(id);
    await _save(); notifyListeners();
  }
  Future<void> toggleBookmark(String id) async {
    bookmarks.contains(id) ? bookmarks.remove(id) : bookmarks.add(id);
    await _save(); notifyListeners();
  }
  Future<void> setMode(Mode value) async { mode = value; await _save(); notifyListeners(); }
}
