import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // 캘린더의 상태를 관리하기 위한 변수들
  CalendarFormat _calendarFormat = CalendarFormat.month; // 월별 보기 형식
  DateTime _focusedDay = DateTime.now();                 // 현재 포커스된 날짜 (기준일)
  DateTime? _selectedDay;                                 // 사용자가 선택한 날짜

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '또미루니 일정 캘린더',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Container(
        color: Colors.white,
        child: TableCalendar(
          // 1. 필수 날짜 범위 설정 (2025년부터 2030년까지 설정)
          firstDay: DateTime.utc(2025, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,

          // 2. 캘린더 형식 및 한글 설정을 위한 구조 (기본 한글 호환)
          calendarFormat: _calendarFormat,
          locale: 'ko_KR', // 툴체인 설정에 따라 동작 (기본은 시스템 언어)

          // 3. 날짜 선택 이벤트 처리
          selectedDayPredicate: (day) {
            // 현재 날짜가 선택된 날짜와 같은지 확인하여 마킹
            return isSameDay(_selectedDay, day);
          },
          onDaySelected: (selectedDay, focusedDay) {
            if (!isSameDay(_selectedDay, selectedDay)) {
              // 다른 날짜를 선택했을 때 상태를 변경하고 화면을 새로고침
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              // 💡 팁: 계획서대로라면 여기서 선택한 날짜의 마감일 정보(TextFormField)나
              // D-day 공부량 팝업을 띄우는 함수를 나중에 추가하면 됩니다!
            }
          },
          onFormatChanged: (format) {
            if (_calendarFormat != format) {
              setState(() {
                _calendarFormat = format;
              });
            }
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },

          // 4. 계획서의 '밝은 파스텔색 감성'을 입히기 위한 디자인 스타일링 [cite: 33]
          calendarStyle: CalendarStyle(
            defaultTextStyle: const TextStyle(color: Colors.black87),
            weekendTextStyle: const TextStyle(color: Colors.redAccent),

            // 오늘 날짜 스타일 (파스텔 블루 계열)
            todayDecoration: BoxDecoration(
              color: Colors.blue[100],
              shape: BoxShape.circle,
            ),
            todayTextStyle: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold
            ),

            // 선택된 날짜 스타일 (파스텔 핑크/레드 계열로 마감 압박감 체감) [cite: 35]
            selectedDecoration: const BoxDecoration(
              color: Colors.pinkAccent,
              shape: BoxShape.circle,
            ),
          ),

          headerStyle: const HeaderStyle(
            formatButtonVisible: false, // 주간/월간 변경 버튼 숨김 (깔끔하게)
            titleCentered: true,
            titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}