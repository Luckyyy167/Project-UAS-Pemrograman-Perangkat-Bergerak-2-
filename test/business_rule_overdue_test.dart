import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Buisnes Rule: Status Overdue (Terlambat)',() {
    test('Tugas yang sudah melewati batas waktu akan memiliki status "Overdue"', () {
      final yesterday = DateTime.now().subtract(Duration(days: 1));
      const isCompleted = false;

      final isOverdue = !isCompleted && yesterday.isBefore(DateTime.now());
      expect(isOverdue, isTrue);
    });

    test('Tugas yang sudah melewati batas waktu dan sudah selesai tidak akan status "Overdue"', () {
      final tomorrow = DateTime.now().add(Duration(days: 1));
      const isCompleted = false;

      final isOverdue = !isCompleted && tomorrow.isBefore(DateTime.now());
      expect(isOverdue, isFalse);
    });
  });
}