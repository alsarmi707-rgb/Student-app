import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'رفيق الطالب',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
  int tab = 0;
  List<Map<String, dynamic>> tasks = [];
  List<Map<String, dynamic>> classes = [];
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> read(String k) =>
        List<Map<String, dynamic>>.from(jsonDecode(p.getString(k) ?? '[]'));
    setState(() {
      prefs = p;
      tasks = read('tasks');
      classes = read('classes');
    });
  }

  void change(VoidCallback action) {
    setState(action);
    prefs!.setString('tasks', jsonEncode(tasks));
    prefs!.setString('classes', jsonEncode(classes));
  }

  Future<void> add() async {
    var name = '';
    var note = '';
    var day = 0;
    final isTask = tab == 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(isTask ? 'مهمة جديدة' : 'محاضرة جديدة'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                autofocus: true,
                decoration: InputDecoration(labelText: isTask ? 'المهمة' : 'المادة'),
                onChanged: (v) => name = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: isTask ? 'موعد التسليم' : 'الوقت والقاعة'),
                onChanged: (v) => note = v,
              ),
              if (!isTask)
                DropdownButton<int>(
                  isExpanded: true,
                  value: day,
                  items: [
                    for (var i = 0; i < days.length; i++)
                      DropdownMenuItem(value: i, child: Text(days[i])),
                  ],
                  onChanged: (v) => update(() => day = v!),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true || name.trim().isEmpty) return;
    change(() {
      if (isTask) {
        tasks.add({'name': na
