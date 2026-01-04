import 'dart:async';
import 'package:flutter/material.dart';
import 'package:usage_stats/usage_stats.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../services/screen_time_service.dart';

class LockModePage extends StatefulWidget {
  const LockModePage({super.key});

  @override
  State<LockModePage> createState() => _LockModePageState();
}

class _LockModePageState extends State<LockModePage> with WidgetsBindingObserver {
  final ScreenTimeService _service = ScreenTimeService();
  final FlutterLocalNotificationsPlugin _notifPlugin = FlutterLocalNotificationsPlugin();

  bool _loading = true;
  List<Map<String, dynamic>> _appList = [];
  final Set<String> _lockedPackages = {};
  Timer? _monitorTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _initNotifications(); // Siapkan sistem notifikasi
    _loadApps();
    _startMonitoring(); // Mulai satpam
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _monitorTimer?.cancel();
    super.dispose();
  }

  /// 1. Inisialisasi Notifikasi
  Future<void> _initNotifications() async {
    // Setting ikon default (pastikan @mipmap/ic_launcher ada di folder android)
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notifPlugin.initialize(initSettings);

    // Minta izin notifikasi (Android 13+)
    _notifPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// 2. Tampilkan Notifikasi Peringatan
  Future<void> _showAlertNotification(String appName) async {
    const androidDetails = AndroidNotificationDetails(
      'lock_channel_id',
      'Lock Alerts',
      channelDescription: 'Peringatan aplikasi terkunci',
      importance: Importance.max, // Agar muncul pop-up (Heads Up)
      priority: Priority.high,
      color: Colors.red,
      playSound: true,
      enableVibration: true,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifPlugin.show(
      0, // ID notifikasi (0 agar ditimpa terus, tidak menumpuk)
      '⚠️ ALERT: $appName LOCKED',
      'You are using a restricted app. Close it now to maintain your streak!',
      details,
    );
  }

  /// 3. Satpam: Cek aplikasi aktif setiap 3 detik
  void _startMonitoring() {
    _monitorTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (_lockedPackages.isEmpty) return;

      // Ambil usage 1 menit terakhir
      DateTime end = DateTime.now();
      DateTime start = end.subtract(const Duration(minutes: 1));

      List<UsageInfo> stats = await UsageStats.queryUsageStats(start, end);

      // Urutkan dari yang paling baru dipakai
      stats.sort((a, b) => (b.lastTimeUsed ?? "0").compareTo(a.lastTimeUsed ?? "0"));

      if (stats.isNotEmpty) {
        // Ambil aplikasi paling atas (paling aktif)
        final currentPkg = stats.first.packageName;

        // Cek apakah aplikasi ini ada di daftar hitam (blacklist)
        // DAN user sedang tidak di dalam aplikasi kita sendiri (AppDash)
        if (currentPkg != null &&
            _lockedPackages.contains(currentPkg) &&
            currentPkg != "com.example.appdash") { // ganti package name sesuai app mu jika perlu

          print("ALERT: $currentPkg terdeteksi!");

          // TEMBAK NOTIFIKASI
          _showAlertNotification(currentPkg);
        }
      }
    });
  }

  Future<void> _loadApps() async {
    setState(() => _loading = true);
    bool granted = await _service.hasPermission();

    if (!granted) {
      await _service.requestPermission();
      granted = await _service.hasPermission();
    }

    if (granted) {
      final List<UsageInfo> usageData = await _service.getTodayUsage();
      final apps = _service.getUsageByApp(usageData);
      setState(() {
        _appList = apps;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  void _toggleLock(String packageName, bool isLocking) {
    setState(() {
      if (isLocking) {
        _lockedPackages.add(packageName);
      } else {
        _lockedPackages.remove(packageName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lock Mode Manager")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Info Panel
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.red.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.notifications_active, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Active Monitor: If you open a locked app, you will receive a strict warning notification.",
                    style: TextStyle(color: Colors.red[900], fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _appList.length,
              itemBuilder: (context, index) {
                final app = _appList[index];
                final pkg = app["package"];
                final isLocked = _lockedPackages.contains(pkg);

                return ListTile(
                  leading: Icon(
                    isLocked ? Icons.lock : Icons.lock_open,
                    color: isLocked ? Colors.red : Colors.grey,
                  ),
                  title: Text(pkg.split('.').last.toUpperCase()), // Tampil nama simpel
                  subtitle: Text(pkg, style: const TextStyle(fontSize: 10)),
                  trailing: Switch(
                    value: isLocked,
                    activeColor: Colors.red,
                    onChanged: (val) => _toggleLock(pkg, val),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}