/*import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class TaskCalendarWidget extends StatefulWidget {
  const TaskCalendarWidget({super.key});

  @override
  State<TaskCalendarWidget> createState() => _TaskCalendarWidgetState();
}

class _TaskCalendarWidgetState extends State<TaskCalendarWidget> {
  List<Meeting> meetings = <Meeting>[];

  @override
  void initState() {
    super.initState();
    meetings = _getDataSource();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SfCalendar(
        view: CalendarView.month,
        showNavigationArrow: true,
        cellEndPadding: 5,
        allowDragAndDrop: true,
        headerHeight: 40,
        headerStyle: CalendarHeaderStyle(
            textAlign: TextAlign.center,
            backgroundColor: Color(0xFF1f1d27),
            textStyle: TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.normal,
                letterSpacing: 5,
                color: Color(0xFFff5eaea),
                fontWeight: FontWeight.w500)),
        viewHeaderHeight: 30,
        viewHeaderStyle: ViewHeaderStyle(
            backgroundColor: Colors.grey,
            dayTextStyle: TextStyle(
                fontSize: 16,
                color: Color(0xFFff5eaea),
                fontWeight: FontWeight.w500),
            dateTextStyle: TextStyle(
                fontSize: 22,
                color: Color(0xFFff5eaea),
                letterSpacing: 2,
                fontWeight: FontWeight.w500)),
        onTap: (CalendarTapDetails details) {
          if (details.targetElement == CalendarElement.calendarCell) {
            _showAddAppointmentDialog(details.date!);
          }
        },
        onAppointmentResizeUpdate: resizeUpdate,
        dataSource: MeetingDataSource(meetings),
        monthViewSettings: MonthViewSettings(
            appointmentDisplayMode: MonthAppointmentDisplayMode.appointment),
        appointmentTextStyle: TextStyle(
            fontSize: 25,
            color: Color(0xFFd89cf6),
            letterSpacing: 5,
            fontWeight: FontWeight.bold),
      ),
    );
  }

  List<Meeting> _getDataSource() {
    final List<Meeting> meetings = <Meeting>[];
    final DateTime today = DateTime.now();
    final DateTime startTime =
    DateTime(today.year, today.month, today.day, 9, 0, 0);
    final DateTime endTime = startTime.add(const Duration(hours: 2));
    meetings.add(Meeting(
        'Conference', startTime, endTime, const Color(0xFF0F8644), false));
    return meetings;
  }

  void resizeUpdate(AppointmentResizeUpdateDetails appointmentResizeUpdateDetails) {
    if (appointmentResizeUpdateDetails.appointment != null &&
        appointmentResizeUpdateDetails.appointment is Meeting) {
      final Meeting appointment = appointmentResizeUpdateDetails.appointment as Meeting;
      final DateTime newStartTime = appointmentResizeUpdateDetails.appointment!.startTime;
      final DateTime newEndTime = appointmentResizeUpdateDetails.appointment!.endTime;

      setState(() {
        appointment.from = newStartTime;
        appointment.to = newEndTime;
      });
    }
  }

  void _showAddAppointmentDialog(DateTime selectedDate) {
    TextEditingController eventNameController = TextEditingController();
    TimeOfDay startTime = TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = TimeOfDay(hour: 10, minute: 0);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add New Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: eventNameController,
                  decoration: InputDecoration(labelText: 'Event Name'),
                ),
                SizedBox(height: 20),
                ListTile(
                  title: Text('Start Time: ${startTime.format(context)}'),
                  trailing: Icon(Icons.access_time),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: startTime,
                    );
                    if (picked != null) {
                      startTime = picked;
                      (context as Element).markNeedsBuild();
                    }
                  },
                ),
                ListTile(
                  title: Text('End Time: ${endTime.format(context)}'),
                  trailing: Icon(Icons.access_time),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: endTime,
                    );
                    if (picked != null) {
                      endTime = picked;
                      (context as Element).markNeedsBuild();
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Add'),
              onPressed: () {
                if (eventNameController.text.isNotEmpty) {
                  final DateTime startDateTime = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day,
                    startTime.hour,
                    startTime.minute,
                  );
                  final DateTime endDateTime = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day,
                    endTime.hour,
                    endTime.minute,
                  );

                  setState(() {
                    meetings.add(
                      Meeting(
                        eventNameController.text,
                        startDateTime,
                        endDateTime,
                        Colors.primaries[meetings.length % Colors.primaries.length],
                        false,
                      ),
                    );
                  });
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }
}

class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Meeting> source) {
    appointments = source;
  }

  @override
  DateTime getStartTime(int index) {
    return appointments![index].from;
  }

  @override
  DateTime getEndTime(int index) {
    return appointments![index].to;
  }

  @override
  String getSubject(int index) {
    return appointments![index].eventName;
  }

  @override
  Color getColor(int index) {
    return appointments![index].background;
  }

  @override
  bool isAllDay(int index) {
    return appointments![index].isAllDay;
  }
}*/


