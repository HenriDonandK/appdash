import 'package:flutter/material.dart';
import 'package:usage_stats/usage_stats.dart';

import '../services/screen_time_service.dart';
import '../widgets/stat_card.dart';
import '../core/dummy_data.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final service = ScreenTimeService();

  bool loading = true;
  bool usingRealData = false;

  int totalMinutes = 0;

  /// DEFAULT LIMIT = 180 menit (3 jam)
  int dailyLimit = 180;

  List<Map<String, dynamic>> apps = [];

  /// fallback demo mode
  void _loadDummy() {
    setState(() {
      usingRealData = false;
      totalMinutes = dummyScreenTime["totalToday"] as int;
      apps = [];
      loading = false;
    });
  }

  /// load data REAL Android screen time
  Future<void> _loadRealData() async {
    setState(() => loading = true);

    try {
      bool granted = await service.hasPermission();

      if (!granted) {
        await service.requestPermission();
        granted = await service.hasPermission();
      }

      if (!granted) {
        _loadDummy();
        return;
      }

      final List<UsageInfo> list = await service.getTodayUsage();

      setState(() {
        totalMinutes = service.getTotalMinutes(list);
        apps = service.getUsageByApp(list);
        usingRealData = true;
        loading = false;
      });
    } catch (_) {
      _loadDummy();
    }
  }

  /// Focus Rate untuk MVP (sederhana)
  double _focusRate(int total) =>
      (total <= dailyLimit) ? 0.9 : 0.6;

  /// ===== LIMIT FEATURE =====

  /// warna status peringatan
  Color getStatusColor(int minutes) {
    if (minutes <= dailyLimit) return Colors.green;
    if (minutes <= dailyLimit + 60) return Colors.orange;
    return Colors.red;
  }

  /// pesan kondisi pemakaian
  String getLimitMessage(int minutes) {
    if (minutes <= dailyLimit) return "Within healthy range";
    if (minutes <= dailyLimit + 60) return "Approaching overuse";
    return "Over limit — take a break";
  }

  /// tombol KURANGI LIMIT
  void decreaseLimit() {
    setState(() {
      if (dailyLimit > 30) {
        dailyLimit -= 30;
      }
    });
  }

  /// tombol TAMBAH LIMIT
  void increaseLimit() {
    setState(() {
      dailyLimit += 30;
    });
  }

  /// =========================

  @override
  void initState() {
    super.initState();
    _loadRealData();
  }

  @override
  Widget build(BuildContext context) {
    final rate = _focusRate(totalMinutes);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, "/profile"),
            icon: const Icon(Icons.person),
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// TOTAL SCREEN TIME
                  StatCard(
                    title: "Total Screen Time (Today)",
                    value: "$totalMinutes minutes",
                    icon: Icons.timer,
                  ),

                  /// FOCUS RATE
                  StatCard(
                    title: "Focus Rate",
                    value: "${(rate * 100).toStringAsFixed(0)}%",
                    icon: Icons.insights,
                  ),

                  /// WARNING CARD
                  Card(
                    color: getStatusColor(totalMinutes)
                        .withValues(alpha: 0.15),
                    child: ListTile(
                      leading: Icon(
                        Icons.warning,
                        color: getStatusColor(totalMinutes),
                        size: 30,
                      ),
                      title: const Text("Usage Condition"),
                      subtitle: Text(
                        getLimitMessage(totalMinutes),
                        style: TextStyle(
                          color: getStatusColor(totalMinutes),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// LIMIT INFO
                  Text("Daily Limit: $dailyLimit minutes"),

                  const SizedBox(height: 6),

                  /// LIMIT CONTROL BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: decreaseLimit,
                        child: const Text("-30m"),
                      ),

                      const SizedBox(width: 12),

                      ElevatedButton(
                        onPressed: increaseLimit,
                        child: const Text("+30m"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  /// MODE INFO
                  Text(
                    usingRealData
                        ? "Real Device Mode (Android)"
                        : "Demo Mode (Dummy Data)",
                    style: TextStyle(
                      color:
                          usingRealData ? Colors.green : Colors.orange,
                    ),
                  ),

                  const SizedBox(height: 8),

                  ElevatedButton(
                    onPressed: _loadRealData,
                    child: const Text("Reload Screen Time"),
                  ),

                  const SizedBox(height: 10),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "App Usage Today",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// APP USAGE LIST
                  Expanded(
                    child: apps.isEmpty
                        ? const Center(
                            child: Text("No app usage data"),
                          )
                        : ListView.builder(
                            itemCount: apps.length,
                            itemBuilder: (_, i) {
                              final app = apps[i];
                              return ListTile(
                                leading: const Icon(Icons.apps),
                                title: Text(app["package"]),
                                trailing: Text(
                                  service.formatMinutes(
                                    app["minutes"],
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  /// NAV BUTTONS
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, "/lockmode"),
                    child: const Text("Open Lock Mode"),
                  ),

                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, "/streak"),
                    child: const Text("View Streak"),
                  ),
                ],
              ),
            ),
    );
  }
}
