import 'package:syncfusion_flutter_calendar/calendar.dart';
import '../../models/meeting.dart';
import '../../providers/expedition-provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

class MeetingDataSource extends CalendarDataSource {
  final BuildContext context;

  MeetingDataSource(List<Meeting> source, this.context) {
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
    // Get the provider from the context
    final provider = Provider.of<ExpeditionProvider>(
      context,
      listen: false,
    );

    // Use the provider's color method
    return provider.getEventColor(appointments![index].eventID);
  }

  @override
  bool isAllDay(int index) {
    return appointments![index].isAllDay;
  }
}