import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'todo_database.g.dart';

// 계획서 기반 데이터 테이블 정의
class Todos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 50)(); // 과목/시험명
  IntColumn get totalAmount => integer()();                     // 총 공부량 (단원 수)
  RealColumn get currentDone => real().withDefault(const Constant(0.0))(); // 현재 완료량
  DateTimeColumn get dueDate => dateTime()();                   // 마감일
}

@DriftDatabase(tables: [Todos])
class TodoDatabase extends _$TodoDatabase {
  TodoDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

// 데이터 추가, 조회, 수정(슬라이더 값 변경 시 사용) 메소드들을 여기에 작성
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}