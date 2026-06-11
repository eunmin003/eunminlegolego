import 'package:calender_sheduler/component/main_calendar.dart';
import 'package:calender_sheduler/component/schedule_bottom_sheet.dart';
import 'package:calender_sheduler/const/colors.dart';
import 'package:calender_sheduler/database/drift_database.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.utc(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  // 💡 또미루니 압박도 계산 알고리즘 함수
  // 현재 진도와 마감일을 기준으로 표정(이모티콘)을 동적으로 결정합니다.
  String _getPressureEmoji(int current, int total, DateTime date) {
    if (total <= 0) return '😊';
    if (current >= total) return '👑'; // 목표 달성 완료!

    // 오늘 날짜와 마감일(선택된 날짜를 마감일 기준으로 가정)의 차이 계산
    final today = DateTime.utc(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final dDay = date.difference(today).inDays;

    if (dDay <= 0) return '☠️'; // 마감 당일 혹은 지남

    int remaining = total - current; // 남은 공부량
    double todayRequired = remaining / dDay; // 오늘 안 미루고 해야 할 양
    double tomorrowRequired = dDay > 1 ? remaining / (dDay - 1) : remaining; // 미뤘을 때 내일 해야 할 양

    double pressureScore = tomorrowRequired - todayRequired; // 미룸의 대가 점수

    if (pressureScore <= 0.1) return '😊'; // 평온
    if (pressureScore <= 0.4) return '😐'; // 보통
    if (pressureScore <= 0.8) return '😰'; // 경고
    if (pressureScore <= 1.5) return '😱'; // 위기
    return '👿'; // 파멸
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: PRIMARY_COLOR,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) {
              return ScheduleBottomSheet(
                selectedDate: selectedDate,
              );
            },
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            MainCalendar(
              selectedDate: selectedDate,
              onDateSelected: onDateSelected,
            ),
            const SizedBox(height: 8.0),
            StreamBuilder<List<Schedule>>(
                stream: GetIt.I<LocalDatabase>().watchSchedules(selectedDate),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.data!.isEmpty) {
                    return const Expanded(
                      child: Center(child: Text('오늘 등록된 일정이 없습니다. 🎉')),
                    );
                  }

                  return Expanded(
                    child: ListView.builder(
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final model = snapshot.data![index];

                          // 데이터에 맞는 실시간 압박도 표정 구하기
                          final emoji = _getPressureEmoji(
                            model.currentAmount,
                            model.amount,
                            selectedDate,
                          );

                          // hex 컬러 문자열을 Flutter Color 객체로 변환 안전 처리
                          Color cardColor;
                          try {
                            cardColor = Color(int.parse('FF${model.colorCode}', radix: 16));
                          } catch (_) {
                            cardColor = PRIMARY_COLOR; // 파싱 실패 시 기본 컬러
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
                            child: Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      // 🎯 압박도 계산 알고리즘 기반으로 변화하는 실시간 표정!
                                      Text(
                                        emoji,
                                        style: const TextStyle(fontSize: 28),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              model.content,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '📊 현재 진도율: ${(model.amount > 0 ? (model.currentAmount / model.amount * 100) : 0).toStringAsFixed(0)}% (${model.currentAmount}/${model.amount})',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${model.startTime.toString().padLeft(2, '0')}:00 ~ ${model.endTime.toString().padLeft(2, '0')}:00',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  // 슬라이더 조절 카드 컴포넌트
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 8),
                                        const Text(
                                          '🏃‍♂️ 완료량 조절:',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87),
                                        ),
                                        Expanded(
                                          child: Slider(
                                            value: model.currentAmount.toDouble(),
                                            min: 0,
                                            max: model.amount.toDouble(),
                                            divisions: model.amount > 0 ? model.amount : 1,
                                            activeColor: cardColor, // 카드 배경색과 맞춰서 일체감 부여
                                            inactiveColor: cardColor.withOpacity(0.2),
                                            thumbColor: cardColor,
                                            onChanged: (double value) async {
                                              // 💡 슬라이더를 움직이면 즉시 로컬 SQLite DB 데이터가 업데이트됩니다.
                                              // 업데이트되면 StreamBuilder가 자동 반응하여 UI를 표정까지 싹 리빌드합니다!
                                              await GetIt.I<LocalDatabase>()
                                                  .updateCurrentAmount(model.id, value.toInt());
                                            },
                                          ),
                                        ),
                                        Text(
                                          '${model.currentAmount}/${model.amount}',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                  );
                }),
          ],
        ),
      ),
    );
  }

  void onDateSelected(DateTime selectedDate, DateTime focusedDate) {
    setState(() {
      this.selectedDate = selectedDate;
    });
  }
}