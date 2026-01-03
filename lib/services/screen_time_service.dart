import 'package:usage_stats/usage_stats.dart';

class ScreenTimeService {

  bool isSystemApp(String p) {
  return p.startsWith("com.android") ||
         p.startsWith("com.google.android") ||
         p.contains("systemui") ||
         p.contains("launcher");
}

  Future<bool> hasPermission() async {
    final result = await UsageStats.checkUsagePermission();
    return result ?? false;
  }

  Future<void> requestPermission() async {
    await UsageStats.grantUsagePermission();
  }

  Future<List<UsageInfo>> getTodayUsage() async {
    final end = DateTime.now();
    final start = DateTime(end.year, end.month, end.day); // start of day


    return await UsageStats.queryUsageStats(start, end);
  }

  int getTotalMinutes(List<UsageInfo> list) {
  double totalSeconds = 0;

  final Map<String, int> appTime = {};

  for (var app in list) {
    final pkg = app.packageName;
    final raw = app.totalTimeInForeground;

    if (pkg == null || raw == null) continue;
    if (isSystemApp(pkg)) continue; // ignore system apps

    final ms = int.tryParse(raw) ?? 0;
    final minutes = (ms / 1000 / 60).round();

    if (minutes == 0) continue;

    /// gabungkan per-app agar tidak double count
    appTime[pkg] = (appTime[pkg] ?? 0) + minutes;
  }

  for (final m in appTime.values) {
    totalSeconds += m * 60;
  }

  return (totalSeconds / 60).round();
}


  /// format waktu
  String formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0) return "$h h $m m";
    return "$m m";
  }

  /// daftar penggunaan per-app
List<Map<String, dynamic>> getUsageByApp(List<UsageInfo> list) {
  final Map<String, int> apps = {};

  for (var app in list) {
    final pkg = app.packageName;
    final raw = app.totalTimeInForeground;

    if (pkg == null || raw == null) continue;
    if (isSystemApp(pkg)) continue;

    final ms = int.tryParse(raw) ?? 0;
    final minutes = (ms / 1000 / 60).round();

    if (minutes == 0) continue;

    apps[pkg] = (apps[pkg] ?? 0) + minutes;
  }

  final result = apps.entries
      .map((e) => {
            "package": e.key,
            "minutes": e.value, // always int
          })
      .toList();

  // SAFE SORT
  result.sort((a, b) {
    final int am = (a["minutes"] ?? 0) as int;
    final int bm = (b["minutes"] ?? 0) as int;
    return bm.compareTo(am);
  });

  return result;
}


}
