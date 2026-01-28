import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../providers/jwt_provider.dart';
import '../providers/calendar_provider.dart';

class CalendarScreen extends StatefulWidget {
  @override
  CalendarScreenState createState() => CalendarScreenState();
}

class CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      final jwtProvider = Provider.of<JwtProvider>(context, listen: false);
      final calendarProvider =
          Provider.of<CalendarProvider>(context, listen: false);

      final nit = jwtProvider.nit;
      final repDigits = jwtProvider.repLastTwoDigits;

      if (nit != null && repDigits != null) {
        calendarProvider.fetchCalendarData(nit, repDigits);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final calendarProvider = Provider.of<CalendarProvider>(context);
    final groupedEvents = calendarProvider.groupedEvents;

    final Map<String, Color> typeColors = {
      "Retención": Colors.red,
      "IVA Bimestral": Colors.green,
      "IVA Cuatrimestral": Colors.teal,
      "PJ": Colors.blue,
      "Persona Natural": Colors.purple,
      "RUB": Colors.orange,
      "RST Bimestral": Colors.brown,
      "RST Anual": Colors.indigo,
    };

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Navigator.pushReplacementNamed(context, '/main');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Calendario')),
        body: Column(
          children: [
            TableCalendar(
              focusedDay: _focusedDay,
              firstDay: DateTime(2024),
              lastDay: DateTime(2030),
              calendarFormat: _calendarFormat,
              availableCalendarFormats: const {
                CalendarFormat.month: '', // 🔸 Esto oculta el selector
              },
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: (day) {
                final dateOnly = DateTime(day.year, day.month, day.day);
                return groupedEvents.entries
                    .where((entry) => entry.value.containsKey(dateOnly))
                    .map((entry) => entry.key)
                    .toList();
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });

                final dateOnly = DateTime(
                    selectedDay.year, selectedDay.month, selectedDay.day);
                final groupedEvents =
                    Provider.of<CalendarProvider>(context, listen: false)
                        .groupedEvents;

                final events = <MapEntry<String, List<String>>>[];

                groupedEvents.forEach((type, datesMap) {
                  if (datesMap.containsKey(dateOnly)) {
                    events.add(MapEntry(type, datesMap[dateOnly]!));
                  }
                });

                if (events.isNotEmpty) {
                  showModalBottomSheet(
                    context: context,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (context) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📅 ${dateOnly.day}/${dateOnly.month}/${dateOnly.year}',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 12),
                          ...events.map((entry) {
                            final type = entry.key;
                            final labels = entry.value;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  type,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: typeColors[type] ?? Colors.black,
                                  ),
                                ),
                                ...labels.map((label) => Padding(
                                      padding: const EdgeInsets.only(
                                          left: 8, top: 2),
                                      child: Text("• $label"),
                                    )),
                                SizedBox(height: 10),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                }
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, date, _) {
                  final dateOnly = DateTime(date.year, date.month, date.day);
                  String? eventType;

                  groupedEvents.forEach((type, dates) {
                    if (dates.containsKey(dateOnly)) {
                      eventType = type;
                    }
                  });

                  if (eventType != null) {
                    final bgColor = typeColors[eventType!] ?? Colors.grey;

                    return Container(
                      margin: EdgeInsets.all(4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    );
                  }

                  return null;
                },
                selectedBuilder: (context, date, _) {
                  return Container(
                    margin: EdgeInsets.all(4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                    color: Colors.redAccent, shape: BoxShape.circle),
                selectedDecoration:
                    BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
