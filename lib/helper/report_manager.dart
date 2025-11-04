class ReportManager {
  static final List<Map<String, dynamic>> reports = [];

  static void addReport({
    required String name,
    required double probability,
    double? timestamp,
    required bool isMatch,
  }) {
    final now = DateTime.now();
    reports.add({
      'name': name,
      'date': "${now.day} ${_monthName(now.month)} ${now.year}",
      'status': isMatch ? 'Match Found' : 'No Match',
      'probability': "${probability.toStringAsFixed(2)}%",
      'timestamp': timestamp != null ? "${timestamp.toStringAsFixed(2)} sec" : null,
      'image': 'https://cdn-icons-png.flaticon.com/512/4333/4333609.png',
    });
  }

  static String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
