import 'package:fidan/data/database/app_database.dart';
import 'package:fidan/features/coach/coach_model.dart';
import 'package:flutter_test/flutter_test.dart';

Session s(DateTime start, int minutes, {SessionStatus? status}) => Session(
  id: '${start.millisecondsSinceEpoch}',
  startedAt: start,
  endedAt: start.add(Duration(minutes: minutes)),
  mode: SessionMode.pomodoro,
  status: status ?? SessionStatus.completed,
  plannedSeconds: minutes * 60,
  actualSeconds: minutes * 60,
  speciesId: 'cam',
  coinsEarned: 0,
  cycleIndex: 0,
  blockingUsed: false,
  createdAt: start,
  updatedAt: start,
);

void main() {
  test('en verimli iki saat', () {
    final d = DateTime(2027, 1, 4);
    final list = [
      s(d.add(const Duration(hours: 10)), 25),
      s(d.add(const Duration(hours: 11)), 50),
      s(d.add(const Duration(hours: 20)), 50),
      s(d.add(const Duration(hours: 21)), 120, status: SessionStatus.withered),
    ];
    expect(bestTwoHours(list), '10:00–12:00');
    expect(bestTwoHours(const []), isNull);
  });
}
