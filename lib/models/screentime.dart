class ScreenTime {
  final int totalMinutes;
  final List<AppUsage> apps;

  ScreenTime({
    required this.totalMinutes,
    required this.apps,
  });
}

class AppUsage {
  final String name;
  final int minutes;

  AppUsage({required this.name, required this.minutes});
}
