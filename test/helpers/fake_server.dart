import 'package:fidan/core/api/api.dart';

/// fidan-server'ın senkron kuralını taklit eder: updatedAt yeni olan kazanır.
class FakeServer implements FidanApi {
  final rows = <String, Map<String, dynamic>>{};
  var seq = 0;
  var pushes = 0;

  /// Gönderme başarısız olur.
  var offline = false;

  @override
  Future<void> push(List<Map<String, dynamic>> changes) async {
    if (offline) throw StateError('offline');
    pushes++;
    for (final c in changes) {
      final key = '${c['table']}/${c['id']}';
      final old = rows[key];
      final at = DateTime.parse(c['updatedAt'] as String);
      if (old != null && !at.isAfter(DateTime.parse(old['updatedAt']))) {
        continue;
      }
      rows[key] = {...c, 'seq': ++seq};
    }
  }

  @override
  Future<PullPage> pull(int since) async {
    final list = rows.values.where((r) => (r['seq'] as int) > since).toList()
      ..sort((a, b) => (a['seq'] as int).compareTo(b['seq'] as int));
    return (
      changes: [
        for (final r in list) {...r}..remove('seq'),
      ],
      cursor: list.isEmpty ? since : list.last['seq'] as int,
      hasMore: false,
    );
  }

  @override
  Future<String> signInWithApple({
    required String identityToken,
    String? authorizationCode,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() => throw UnimplementedError();

  Map<String, dynamic> remoteConfig = {};

  @override
  Future<Map<String, dynamic>> config() async => remoteConfig;

  List<String> planSteps = ['Read the slides', 'Summarize', 'Solve problems'];
  CoachError? coachError;
  String? lastTask;

  @override
  Future<List<String>> coachPlan(String task, String lang) async {
    if (coachError != null) throw CoachException(coachError!);
    lastTask = task;
    return planSteps;
  }

  @override
  Future<WeeklyReview> coachWeekly(
    DateTime weekStart,
    String lang,
    Map<String, Object?> stats,
  ) async {
    if (coachError != null) throw CoachException(coachError!);
    return (comment: 'Good week.', tip: 'Study in the morning.');
  }
}
