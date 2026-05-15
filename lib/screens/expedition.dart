import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import '../models/activity.dart';
import '../providers/activity-provider.dart';
import '../providers/authNotifier-provider.dart';
import '../providers/expedition-provider.dart';
import '../models/meeting.dart';
import 'package:intl/intl.dart';

import '../providers/user-role-provider.dart';
import 'calendar/meeting-data-source.dart';

class Expedition extends StatefulWidget {
  const Expedition({Key? key}) : super(key: key);

  @override
  State<Expedition> createState() => _ExpeditionState();
}

class _ExpeditionState extends State<Expedition> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpeditionProvider>(context, listen: false).getMeetingData();
    });
  }

  void _showAddEventDialog() {
    final formKey = GlobalKey<FormState>();
    TextEditingController eventNameController = TextEditingController();
    TextEditingController addressController = TextEditingController();
    TextEditingController contactController = TextEditingController();
    TextEditingController projectTypeController = TextEditingController();
    TextEditingController commentController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    TextEditingController startTimeController = TextEditingController();
    TextEditingController endTimeController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(child: const Text('Randevu Ekle')),
              content: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Konu",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: eventNameController,
                            decoration: const InputDecoration(
                              //labelText: 'Konu',
                              hintText: 'Konu giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Adres",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: addressController,
                            decoration: const InputDecoration(
                              //labelText: 'Adres',
                              hintText: 'Adres giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("İletişim Numarası",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: contactController,
                            decoration: const InputDecoration(
                              //labelText: 'İleşim Numarası',
                              hintText: 'İleşim Numarası giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Proje Tipi",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: projectTypeController,
                            decoration: const InputDecoration(
                              //labelText: 'Proje Tipi',
                              hintText: 'Proje tipi giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Tarih",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: dateController,
                            decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              suffixIcon: Icon(Icons.calendar_month),
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (pickedDate != null) {
                                String formattedDate =
                                    DateFormat('dd/MM/yyyy').format(pickedDate);
                                setState(() {
                                  dateController.text = formattedDate;
                                  selectedDate = pickedDate;
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Başlangıç Saati",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: startTimeController,
                            decoration: InputDecoration(
                              //labelText: 'Başlangıc Saati',
                              hintText: 'Başlangıc saati giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.access_time),
                            ),
                            onTap: () async {
                              final pickedTime = await showTimePicker(
                                context: context,
                                initialTime: startTime,
                              );
                              if (pickedTime != null) {
                                setState(() {
                                  startTime = pickedTime;
                                  startTimeController.text =
                                      "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Bitiş Saati",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: endTimeController,
                            decoration: InputDecoration(
                              //labelText: 'Bitiş saati',
                              hintText: 'Bitiş saati giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.access_time),
                            ),
                            onTap: () async {
                              final pickedTime = await showTimePicker(
                                context: context,
                                initialTime: endTime,
                              );
                              if (pickedTime != null) {
                                setState(() {
                                  endTime = pickedTime;
                                  endTimeController.text =
                                      "${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}";
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Açıklama",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            minLines: 3,
                            controller: commentController,
                            decoration: const InputDecoration(
                              //labelText: 'Açıklama yazınız...',
                              hintText: 'Açıklama yazınız...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            maxLines: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final from = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        startTime.hour,
                        startTime.minute,
                      );
                      final to = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        endTime.hour,
                        endTime.minute,
                      );

                      if (to.isBefore(from)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Bitiş saati, başlangıç saatinden sonra olmalıdır.')),
                        );
                        return;
                      }

                      try {
                        ActivityProvider _activityProvider= Provider.of<ActivityProvider>(context,
                            listen: false);
                        await Provider.of<ExpeditionProvider>(context,
                                listen: false)
                            .addMeeting({
                          'eventName': eventNameController.text ?? '',
                          'from': from ?? '',
                          'to': to ?? '',
                          'address': addressController.text ?? '',
                          'contactPerson': contactController.text ?? '',
                          'projectType': projectTypeController.text ?? '',
                          'comment': commentController.text ?? '',
                          'isAllDay': false,
                        });

                        Activity activity = Activity(
                          id: '',
                          type: 'create',
                          title: 'Yeni Keşif Oluşturdu',
                          description: '${eventNameController.text} keşif eklendi' ?? '',
                          date: DateTime.now(),
                          user: Hive.box("userbox").get("name").toString() ?? '',
                          color: 'green',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Randevu başarıyla eklendi')),
                        );
                        await _activityProvider.addActivity(activity);

                        Navigator.pop(context);

                        setState(() {
                          eventNameController.clear();
                          addressController.clear();
                          contactController.clear();
                          projectTypeController.clear();
                          commentController.clear();
                          dateController.clear();
                          startTimeController.clear();
                          endTimeController.clear();
                        });
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Hata: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddEventDialogMobile() {
    final formKey = GlobalKey<FormState>();
    TextEditingController eventNameController = TextEditingController();
    TextEditingController addressController = TextEditingController();
    TextEditingController contactController = TextEditingController();
    TextEditingController projectTypeController = TextEditingController();
    TextEditingController commentController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    TextEditingController startTimeController = TextEditingController();
    TextEditingController endTimeController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
    TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(child: const Text('Randevu Ekle')),
              content: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Konu",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: eventNameController,
                            decoration: const InputDecoration(
                              //labelText: 'Konu',
                              hintText: 'Konu giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                            value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Adres",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: addressController,
                            decoration: const InputDecoration(
                              //labelText: 'Adres',
                              hintText: 'Adres giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                            value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("İletişim Numarası",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: contactController,
                            decoration: const InputDecoration(
                              //labelText: 'İleşim Numarası',
                              hintText: 'İleşim Numarası giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                            value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Proje Tipi",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: projectTypeController,
                            decoration: const InputDecoration(
                              //labelText: 'Proje Tipi',
                              hintText: 'Proje tipi giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) =>
                            value!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Tarih",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: dateController,
                            decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              suffixIcon: Icon(Icons.calendar_month),
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (pickedDate != null) {
                                String formattedDate =
                                DateFormat('dd/MM/yyyy').format(pickedDate);
                                setState(() {
                                  dateController.text = formattedDate;
                                  selectedDate = pickedDate;
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Başlangıç Saati",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: startTimeController,
                            decoration: InputDecoration(
                              //labelText: 'Başlangıc Saati',
                              hintText: 'Başlangıc saati giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.access_time),
                            ),
                            onTap: () async {
                              final pickedTime = await showTimePicker(
                                context: context,
                                initialTime: startTime,
                              );
                              if (pickedTime != null) {
                                setState(() {
                                  startTime = pickedTime;
                                  startTimeController.text =
                                  "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Bitiş Saati",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            controller: endTimeController,
                            decoration: InputDecoration(
                              //labelText: 'Bitiş saati',
                              hintText: 'Bitiş saati giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.access_time),
                            ),
                            onTap: () async {
                              final pickedTime = await showTimePicker(
                                context: context,
                                initialTime: endTime,
                              );
                              if (pickedTime != null) {
                                setState(() {
                                  endTime = pickedTime;
                                  endTimeController.text =
                                  "${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}";
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Açıklama",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                              Text("*",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                          child: TextFormField(
                            minLines: 3,
                            controller: commentController,
                            decoration: const InputDecoration(
                              //labelText: 'Açıklama yazınız...',
                              hintText: 'Açıklama yazınız...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            maxLines: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final from = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        startTime.hour,
                        startTime.minute,
                      );
                      final to = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        endTime.hour,
                        endTime.minute,
                      );

                      if (to.isBefore(from)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Bitiş saati, başlangıç saatinden sonra olmalıdır.')),
                        );
                        return;
                      }

                      try {
                        ActivityProvider _activityProvider= Provider.of<ActivityProvider>(context,
                            listen: false);
                        await Provider.of<ExpeditionProvider>(context,
                            listen: false)
                            .addMeeting({
                          'eventName': eventNameController.text ?? '',
                          'from': from ?? '',
                          'to': to ?? '',
                          'address': addressController.text ?? '',
                          'contactPerson': contactController.text ?? '',
                          'projectType': projectTypeController.text ?? '',
                          'comment': commentController.text ?? '',
                          'isAllDay': false,
                        });

                        Activity activity = Activity(
                          id: '',
                          type: 'create',
                          title: 'Yeni Keşif Oluşturdu',
                          description: '${eventNameController.text} keşif eklendi' ?? '',
                          date: DateTime.now(),
                          user: Hive.box("userbox").get("name").toString() ?? '',
                          color: 'green',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Randevu başarıyla eklendi')),
                        );
                        await _activityProvider.addActivity(activity);

                        Navigator.pop(context);

                        setState(() {
                          eventNameController.clear();
                          addressController.clear();
                          contactController.clear();
                          projectTypeController.clear();
                          commentController.clear();
                          dateController.clear();
                          startTimeController.clear();
                          endTimeController.clear();
                        });
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Hata: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAppointmentDetails(Meeting meeting) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(child: Text('Randevu Detayları')),
          content: SingleChildScrollView(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.25,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDetailRow('Konu:', meeting.eventName),
                  _buildDetailRow('Adres:', meeting.address),
                  _buildDetailRow('İletişim Numarası:', meeting.contactPerson),
                  _buildDetailRow('Proje Tipi:', meeting.projectType),
                  _buildDetailRow('Başlangıç Tarihi:',
                      DateFormat('dd/MM/yyyy HH:mm').format(meeting.from!)),
                  _buildDetailRow('Bitiş Tarihi:',
                      DateFormat('dd/MM/yyyy HH:mm').format(meeting.to!)),
                  _buildDetailRow('Yorum:', meeting.comment),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kapat'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await Provider.of<ExpeditionProvider>(context, listen: false)
                      .deleteMeeting(meeting.eventID!);
                  // 2. DOĞRUDAN ActivityDB'ye DELETE aktivitesi ekle
                  await FirebaseFirestore.instance
                      .collection("ActivityDB")
                      .add({
                    'type': 'delete',
                    'title': 'Keşif Sildi',
                    'description': '${meeting.eventName} keşif silindi',
                    'date': Timestamp.now(),
                    'user': Hive.box("userbox").get("name").toString(),
                    'color': 'red',
                  });

                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting: $e')),
                  );
                }
              },
              child: const Text(
                'Bu Rendevuyu Sil',
                style: TextStyle(color: Colors.red),
              ),
            ),
            /*IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                try {
                  await Provider.of<ExpeditionProvider>(context, listen: false)
                      .deleteMeeting(meeting.eventID!);
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting: $e')),
                  );
                }
              },
            ),*/
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value ?? 'N/A')),
        ],
      ),
    );
  }

  Color _getRandomColor() {
    return Color((Random().nextDouble() * 0xFFFFFF).toInt()).withOpacity(1.0);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpeditionProvider>(context);
    final userProvider = Provider.of<UserRoleProvider>(context);
    final authNotifier = Provider.of<AuthNotifier>(context); // ADD THIS

    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      provider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = provider.canViewExpedition;
    final canCreate = provider.canCreateExpedition;
    final canEdit = provider.canEditExpedition;
    final canDelete = provider.canDeleteExpedition;

    return Responsive(
      mobile: !canView
          ? Container(
              padding: EdgeInsets.all(20),
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.block, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Erişim Engellendi',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.red),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Teklifleri görüntüleme yetkiniz bulunmamaktadır',
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Lütfen yöneticinizle iletişime geçin',
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                  ],
                ),
              ),
            )
          : Container(
              margin: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Keşif",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                      ),
                      canCreate
                          ? InkWell(
                              child: Container(
                                margin: const EdgeInsets.all(10.0),
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors
                                          .green, // Outline border color
                                      width: 2.0, // Outline border width
                                    ),
                                    borderRadius: BorderRadius.circular(0)),
                                child: Row(
                                  children: [
                                    Icon(Icons.add, color: Colors.green, size: 12,),
                                    Text(
                                      "Keşif Ekle",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.green),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () {
                                _showAddEventDialogMobile();
                              })
                          : SizedBox.shrink(),
                    ],
                  ),
                  SizedBox(height: 10,),
                  Expanded(
                    child: provider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SfCalendar(
                            backgroundColor: Colors.white,
                            view: CalendarView.month,
                            showNavigationArrow: true,
                            cellEndPadding: 5,
                            headerHeight: 60,
                            // Enable appointment resizing
                            allowAppointmentResize: true,
                            headerStyle: CalendarHeaderStyle(
                                textAlign: TextAlign.center,
                                backgroundColor: Color(0xff161f46),
                                textStyle: TextStyle(
                                    fontSize: 18,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 5,
                                    color: Color(0xFFff5eaea),
                                    fontWeight: FontWeight.w500)),
                            viewHeaderHeight: 40,
                            viewHeaderStyle: ViewHeaderStyle(
                                backgroundColor: Color(0xffffd966),
                                dayTextStyle: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500),
                                dateTextStyle: TextStyle(
                                    fontSize: 22,
                                    color: Color(0xFFff5eaea),
                                    letterSpacing: 2,
                                    fontWeight: FontWeight.w500)),
                            dataSource: MeetingDataSource(
                                provider.meetingModelDataList,
                                context = context),
                            monthViewSettings: const MonthViewSettings(
                              appointmentDisplayMode:
                                  MonthAppointmentDisplayMode.appointment,
                            ),
                            appointmentTextStyle: TextStyle(
                                fontSize: 16, // Reduced from 25
                                color: Colors.white,
                                letterSpacing: 2, // Reduced from 5
                                fontWeight: FontWeight
                                    .w600 // Slightly lighter than bold
                                ),
                            onTap: (details) {
                              if (details.appointments != null &&
                                  details.appointments!.isNotEmpty) {
                                _showAppointmentDetails(
                                    details.appointments!.first as Meeting);
                              }
                            },
                          ),
                  ),
                ],
              ),
            ),
      tablet: !canView
          ? Container(
              padding: EdgeInsets.all(20),
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.block, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Erişim Engellendi',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.red),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Teklifleri görüntüleme yetkiniz bulunmamaktadır',
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Lütfen yöneticinizle iletişime geçin',
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                  ],
                ),
              ),
            )
          : Container(
              margin: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Card(
                        child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Keşif",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),
                        canCreate
                            ? InkWell(
                                child: Container(
                                  padding: const EdgeInsets.all(10.0),
                                  margin: const EdgeInsets.all(10.0),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors
                                            .green, // Outline border color
                                        width: 2.0, // Outline border width
                                      ),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        "+",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.green),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        "Keşif Ekle",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
                                ),
                                onTap: () {
                                  _showAddEventDialog();
                                })
                            : SizedBox.shrink(),
                      ],
                    )),
                  ),
                  Expanded(
                    child: provider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SfCalendar(
                            backgroundColor: Colors.white,
                            view: CalendarView.month,
                            showNavigationArrow: true,
                            cellEndPadding: 5,
                            headerHeight: 60,
                            // Enable appointment resizing
                            allowAppointmentResize: true,
                            headerStyle: CalendarHeaderStyle(
                                textAlign: TextAlign.center,
                                backgroundColor: Color(0xff161f46),
                                textStyle: TextStyle(
                                    fontSize: 18,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 5,
                                    color: Color(0xFFff5eaea),
                                    fontWeight: FontWeight.w500)),
                            viewHeaderHeight: 40,
                            viewHeaderStyle: ViewHeaderStyle(
                                backgroundColor: Color(0xffffd966),
                                dayTextStyle: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500),
                                dateTextStyle: TextStyle(
                                    fontSize: 22,
                                    color: Color(0xFFff5eaea),
                                    letterSpacing: 2,
                                    fontWeight: FontWeight.w500)),
                            dataSource: MeetingDataSource(
                                provider.meetingModelDataList,
                                context = context),
                            monthViewSettings: const MonthViewSettings(
                              appointmentDisplayMode:
                                  MonthAppointmentDisplayMode.appointment,
                            ),
                            appointmentTextStyle: TextStyle(
                                fontSize: 16, // Reduced from 25
                                color: Colors.white,
                                letterSpacing: 2, // Reduced from 5
                                fontWeight: FontWeight
                                    .w600 // Slightly lighter than bold
                                ),
                            onTap: (details) {
                              if (details.appointments != null &&
                                  details.appointments!.isNotEmpty) {
                                _showAppointmentDetails(
                                    details.appointments!.first as Meeting);
                              }
                            },
                          ),
                  ),
                ],
              ),
            ),
      desktop: !canView
          ? Container(
              padding: EdgeInsets.all(20),
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.block, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Erişim Engellendi',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.red),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Teklifleri görüntüleme yetkiniz bulunmamaktadır',
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Lütfen yöneticinizle iletişime geçin',
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                  ],
                ),
              ),
            )
          : Container(
              margin: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Card(
                        child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Keşif",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),
                        canCreate
                            ? InkWell(
                                child: Container(
                                  padding: const EdgeInsets.all(10.0),
                                  margin: const EdgeInsets.all(10.0),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors
                                            .green, // Outline border color
                                        width: 2.0, // Outline border width
                                      ),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        "+",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.green),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        "Keşif Ekle",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
                                ),
                                onTap: () {
                                  _showAddEventDialog();
                                })
                            : SizedBox.shrink(),
                      ],
                    )),
                  ),
                  Expanded(
                    child: provider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SfCalendar(
                            backgroundColor: Colors.white,
                            view: CalendarView.month,
                            showNavigationArrow: true,
                            cellEndPadding: 5,
                            headerHeight: 60,
                            // Enable appointment resizing
                            allowAppointmentResize: true,
                            headerStyle: CalendarHeaderStyle(
                                textAlign: TextAlign.center,
                                backgroundColor: Color(0xff161f46),
                                textStyle: TextStyle(
                                    fontSize: 18,
                                    fontStyle: FontStyle.normal,
                                    letterSpacing: 5,
                                    color: Color(0xFFff5eaea),
                                    fontWeight: FontWeight.w500)),
                            viewHeaderHeight: 40,
                            viewHeaderStyle: ViewHeaderStyle(
                                backgroundColor: Color(0xffffd966),
                                dayTextStyle: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500),
                                dateTextStyle: TextStyle(
                                    fontSize: 22,
                                    color: Color(0xFFff5eaea),
                                    letterSpacing: 2,
                                    fontWeight: FontWeight.w500)),
                            dataSource: MeetingDataSource(
                                provider.meetingModelDataList,
                                context = context),
                            monthViewSettings: const MonthViewSettings(
                              appointmentDisplayMode:
                                  MonthAppointmentDisplayMode.appointment,
                            ),
                            appointmentTextStyle: TextStyle(
                                fontSize: 16, // Reduced from 25
                                color: Colors.white,
                                letterSpacing: 2, // Reduced from 5
                                fontWeight: FontWeight
                                    .w600 // Slightly lighter than bold
                                ),
                            onTap: (details) {
                              if (details.appointments != null &&
                                  details.appointments!.isNotEmpty) {
                                _showAppointmentDetails(
                                    details.appointments!.first as Meeting);
                              }
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
