import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'drift_database.g.dart'; // 💡 파일 이름과 똑같이 맞추기!

// 1. 테이블 정의 (은민님의 실제 테이블 클래스명 확인 필요)
class Schedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get content => text()();
  IntColumn get startTime => integer()();
  IntColumn get endTime => integer()();
  IntColumn get amount => integer()();
  IntColumn get currentAmount => integer().withDefault(const Constant(0))();
  TextColumn get colorCode => text()();
  DateTimeColumn get date => dateTime()();
}

// 2. 데이터베이스 클래스 정의
@DriftDatabase(tables: [Schedules]) // 💡 여기에 Schedules 테이블이 등록되어 있어야 합니다.
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // 기존에 있던 watchSchedules 등 다른 쿼리문들...
  Stream<List<Schedule>> watchSchedules(DateTime date) {
    return (select(schedules)..where((tbl) => tbl.date.equals(date))).watch();
  }

  // 🎯 [수정 포인트] updateCurrentAmount 함수는 반드시 이 클래스 '중괄호 안'에 넣어야 합니다!
  Future<int> updateCurrentAmount(int id, int currentAmount) {
    // schedules 밑에 계속 빨간 줄이 간다면 s를 빼고 schedule로 적어보세요!
    return (update(schedules)..where((tbl) => tbl.id.equals(id))).write(
      SchedulesCompanion(
        currentAmount: Value(currentAmount),
      ),
    );
  }
}

// 데이터베이스 연결 함수 (기존 코드 그대로 유지)
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}