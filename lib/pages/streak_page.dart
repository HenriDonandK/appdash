import 'package:flutter/material.dart';
import '../core/dummy_data.dart';

class StreakPage extends StatefulWidget {
  const StreakPage({super.key});

  @override
  State<StreakPage> createState() => _StreakPageState();
}

class _StreakPageState extends State<StreakPage> {
  late int streak;

  @override
  void initState() {
    streak = dummyScreenTime["streak"] as int;
    super.initState();
  }

  void _increase() => setState(() => streak++);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Healthy Streak")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "$streak Days",
              style: const TextStyle(
                  fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _increase,
              child: const Text("Mark Today as Success"),
            )
          ],
        ),
      ),
    );
  }
}
