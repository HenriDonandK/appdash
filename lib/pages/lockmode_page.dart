import 'package:flutter/material.dart';

class LockModePage extends StatefulWidget {
  const LockModePage({super.key});

  @override
  State<LockModePage> createState() => _LockModePageState();
}

class _LockModePageState extends State<LockModePage> {
  bool isLocked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lock Mode")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isLocked ? Icons.lock : Icons.lock_open, size: 80),
            const SizedBox(height: 12),
            Text(isLocked ? "Mode Active" : "Mode Off"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => setState(() => isLocked = !isLocked),
              child: Text(isLocked ? "Disable" : "Activate"),
            )
          ],
        ),
      ),
    );
  }
}
