import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:icons_flutter/icons_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../providers/category-project-provider.dart';
import '../providers/mainscreen-change-notifier.dart';

class Project extends StatefulWidget {
  const Project({super.key});

  @override
  State<Project> createState() => _ProjectState();
}

class _ProjectState extends State<Project> {
  String? _selectedDropdownState;
  // Change your state variables
  PlatformFile? _pickedFile;
  Uint8List? webFileBytes;

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    //TextEditingController projectCodeController = TextEditingController();
    TextEditingController projectNameController = TextEditingController();
    TextEditingController startDateController = TextEditingController();
    TextEditingController endDateController = TextEditingController();

    //TextEditingController customerNameController = TextEditingController();
    //TextEditingController addressController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    //TextEditingController persResponsibleController = TextEditingController();
    //TextEditingController commentController = TextEditingController();

    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Proje Ekle')),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.5,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Kodu	",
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: projectCodeController,
                          decoration: InputDecoration(
                            labelText: 'Proje Kodu giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Malzeme Kodu	 giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Adı	",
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
                    Container(
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: projectNameController,
                          decoration: InputDecoration(
                            hintText: 'Proje adı	 giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen proje Adı	 giriniz';
                            }
                            return null;
                          }),
                    ),
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Müşteri Adı	",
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: customerNameController,
                          decoration: InputDecoration(
                            labelText: 'Müşteri adı	 giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen müşteri Adı	 giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    /*Container(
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: addressController,
                          decoration: InputDecoration(
                            labelText: 'Adres giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen adres giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Başlangıç Tarihi",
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
                    Container(
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextField(
                        controller: startDateController,
                        decoration: InputDecoration(
                            //labelText: 'Tarihi (dd/MM/yyyy)',
                            hintText: 'Başlangıç Tarihi giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month)),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate =
                                DateFormat('dd/MM/yyyy').format(pickedDate);
                            setState(() {
                              startDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Bitiş Tarihi",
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
                    Container(
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextField(
                        controller: endDateController,
                        decoration: InputDecoration(
                            //labelText: 'Tarihi (dd/MM/yyyy)',
                            hintText: 'Bitiş Tarihi giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month)),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate =
                                DateFormat('dd/MM/yyyy').format(pickedDate);
                            setState(() {
                              endDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Saati",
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
                    Container(
                      margin: const EdgeInsets.all(8.0),
                      child: TextField(
                        controller: timeController,
                        decoration: InputDecoration(
                          labelText: 'Saati',
                          hintText: 'Saat giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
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
                              // Format as HH:mm (24-hour format)
                              timeController.text =
                                  "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
                            });
                          }
                        },
                      ),
                    ),*/
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Durumu",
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
                    Container(
                      padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      decoration: BoxDecoration(color: Colors.white),
                      child: DropdownButtonFormField(
                        dropdownColor: Colors.white,
                        iconDisabledColor: Colors.black,
                        iconEnabledColor: Colors.black,
                        isDense: true,
                        isExpanded: true,
                        hint: Text("Seç"),
                        value: _selectedDropdownState,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "Başlanmadı",
                            child: Text("Başlanmadı"),
                          ),
                          DropdownMenuItem(
                            value: "Devam Ediyor",
                            child: Text("Devam Ediyor"),
                          ),
                          DropdownMenuItem(
                            value: "Tamamlandı",
                            child: Text("Tamamlandı"),
                          ),
                          DropdownMenuItem(
                            value: "Askıda",
                            child: Text("Askıda"),
                          ),
                          DropdownMenuItem(
                            value: "İptal Edildi",
                            child: Text("İptal Edildi"),
                          ),
                          DropdownMenuItem(
                            value: "Teslim Edildi",
                            child: Text("Teslim Edildi"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownState = newValue!;
                          });
                          //_formKey.currentState?.validate();
                        },
                        /*validator: (value) =>
                                  value == null || value.isEmpty
                                      ? 'Lüften çalışma türü seçiniz'
                                      : null,*/
                      ),
                    ),
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sorumlu Personel",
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: persResponsibleController,
                          decoration: InputDecoration(
                            labelText: 'Sorumlu personel giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen sorumlu personel giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Belge Yükle",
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
                    GestureDetector(
                      child: Container(
                        height: 80,
                        width: double.infinity,
                        alignment: Alignment.center,
                        margin: EdgeInsets.symmetric(horizontal: 60),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.0),
                          color: Color(0xfff5f9fc),
                          border: Border.all(
                            color: _pickedFile == null
                                ? Colors.black
                                : Colors.transparent,
                            width: 1.0,
                          ),
                        ),
                        child: _pickedFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cloud_upload, color: Colors.grey),
                                  Text(
                                    "Dosya Yükle",
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ],
                              )
                            : _buildFilePreview(),
                      ),
                      onTap: () async {
                        await _pickFile(); // pick işlemi async olduğu için beklenmeli
                        setState(() {}); // ana widget'ı rebuild etmek için
                      },
                    ),*/
                    /*Container(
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          maxLines: 3,
                          controller: commentController,
                          decoration: InputDecoration(
                            labelText: 'Açıklama giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          }),
                    ),*/
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                child: Text('Kaydet'),
                onPressed: () async {
                  // Validate required fields
                  if (projectNameController.text.isEmpty ||
                      startDateController.text.isEmpty ||
                      endDateController.text.isEmpty ||
                      _selectedDropdownState!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    // Get the provider
                    final categoryProjectProvider =
                        Provider.of<CategoryProjectProvider>(context,
                            listen: false);
                    final _uuid = Uuid();
                    final String id = _uuid.v4();
                    // Create a new invoice object
                    final newInvoice = {
                      'id': id,
                      'categoryName': projectNameController.text,
                      //'startDate': startDateController.text,
                      //'endDate': endDateController.text,
                      //'projectState': _selectedDropdownState,
                    };

                    // Add to Firestore through the provider
                    await categoryProjectProvider
                        .addCategoryProject(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Proje başarıyla eklendi')),
                    );
                    setState(() {
                      projectNameController.clear();
                      startDateController.clear();
                      endDateController.clear();
                      _selectedDropdownState=null;
                    });
                  } catch (e) {
                    // Show error message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata oluştu: $e')),
                    );
                  }
                },
              ),
              TextButton(
                child: Text('İptal'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        });
      },
    );
  }

  void _showAddRowDialogMobile() {
    //TextEditingController projectCodeController = TextEditingController();
    TextEditingController projectNameController = TextEditingController();
    TextEditingController startDateController = TextEditingController();
    TextEditingController endDateController = TextEditingController();

    //TextEditingController customerNameController = TextEditingController();
    //TextEditingController addressController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    //TextEditingController persResponsibleController = TextEditingController();
    //TextEditingController commentController = TextEditingController();

    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
    TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Proje Ekle')),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Kodu	",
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: projectCodeController,
                          decoration: InputDecoration(
                            labelText: 'Proje Kodu giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Malzeme Kodu	 giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Adı	",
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
                    Container(
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: projectNameController,
                          decoration: InputDecoration(
                            hintText: 'Proje adı	 giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen proje Adı	 giriniz';
                            }
                            return null;
                          }),
                    ),
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Müşteri Adı	",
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: customerNameController,
                          decoration: InputDecoration(
                            labelText: 'Müşteri adı	 giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen müşteri Adı	 giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    /*Container(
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: addressController,
                          decoration: InputDecoration(
                            labelText: 'Adres giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen adres giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Başlangıç Tarihi",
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
                    Container(
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextField(
                        controller: startDateController,
                        decoration: InputDecoration(
                          //labelText: 'Tarihi (dd/MM/yyyy)',
                            hintText: 'Başlangıç Tarihi giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month)),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate =
                            DateFormat('dd/MM/yyyy').format(pickedDate);
                            setState(() {
                              startDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Bitiş Tarihi",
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
                    Container(
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextField(
                        controller: endDateController,
                        decoration: InputDecoration(
                          //labelText: 'Tarihi (dd/MM/yyyy)',
                            hintText: 'Bitiş Tarihi giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month)),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate =
                            DateFormat('dd/MM/yyyy').format(pickedDate);
                            setState(() {
                              endDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Saati",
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
                    Container(
                      margin: const EdgeInsets.all(8.0),
                      child: TextField(
                        controller: timeController,
                        decoration: InputDecoration(
                          labelText: 'Saati',
                          hintText: 'Saat giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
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
                              // Format as HH:mm (24-hour format)
                              timeController.text =
                                  "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
                            });
                          }
                        },
                      ),
                    ),*/
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Durumu",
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
                    Container(
                      padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                      margin: const EdgeInsets.only(left: 8.0, right: 8.0),
                      decoration: BoxDecoration(color: Colors.white),
                      child: DropdownButtonFormField(
                        dropdownColor: Colors.white,
                        iconDisabledColor: Colors.black,
                        iconEnabledColor: Colors.black,
                        isDense: true,
                        isExpanded: true,
                        hint: Text("Seç"),
                        value: _selectedDropdownState,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "Başlanmadı",
                            child: Text("Başlanmadı"),
                          ),
                          DropdownMenuItem(
                            value: "Devam Ediyor",
                            child: Text("Devam Ediyor"),
                          ),
                          DropdownMenuItem(
                            value: "Tamamlandı",
                            child: Text("Tamamlandı"),
                          ),
                          DropdownMenuItem(
                            value: "Askıda",
                            child: Text("Askıda"),
                          ),
                          DropdownMenuItem(
                            value: "İptal Edildi",
                            child: Text("İptal Edildi"),
                          ),
                          DropdownMenuItem(
                            value: "Teslim Edildi",
                            child: Text("Teslim Edildi"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownState = newValue!;
                          });
                          //_formKey.currentState?.validate();
                        },
                        /*validator: (value) =>
                                  value == null || value.isEmpty
                                      ? 'Lüften çalışma türü seçiniz'
                                      : null,*/
                      ),
                    ),
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sorumlu Personel",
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          controller: persResponsibleController,
                          decoration: InputDecoration(
                            labelText: 'Sorumlu personel giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen sorumlu personel giriniz';
                            }
                            return null;
                          }),
                    ),*/
                    /*Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Belge Yükle",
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
                    GestureDetector(
                      child: Container(
                        height: 80,
                        width: double.infinity,
                        alignment: Alignment.center,
                        margin: EdgeInsets.symmetric(horizontal: 60),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.0),
                          color: Color(0xfff5f9fc),
                          border: Border.all(
                            color: _pickedFile == null
                                ? Colors.black
                                : Colors.transparent,
                            width: 1.0,
                          ),
                        ),
                        child: _pickedFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cloud_upload, color: Colors.grey),
                                  Text(
                                    "Dosya Yükle",
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ],
                              )
                            : _buildFilePreview(),
                      ),
                      onTap: () async {
                        await _pickFile(); // pick işlemi async olduğu için beklenmeli
                        setState(() {}); // ana widget'ı rebuild etmek için
                      },
                    ),*/
                    /*Container(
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
                    Container(
                      margin: EdgeInsets.all(8.0),
                      child: TextFormField(
                          maxLines: 3,
                          controller: commentController,
                          decoration: InputDecoration(
                            labelText: 'Açıklama giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          }),
                    ),*/
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                child: Text('Kaydet'),
                onPressed: () async {
                  // Validate required fields
                  if (projectNameController.text.isEmpty ||
                      startDateController.text.isEmpty ||
                      endDateController.text.isEmpty ||
                      _selectedDropdownState!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                          Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    // Get the provider
                    final categoryProjectProvider =
                    Provider.of<CategoryProjectProvider>(context,
                        listen: false);
                    final _uuid = Uuid();
                    final String id = _uuid.v4();
                    // Create a new invoice object
                    final newInvoice = {
                      'id': id,
                      'categoryName': projectNameController.text,
                      //'startDate': startDateController.text,
                      //'endDate': endDateController.text,
                      //'projectState': _selectedDropdownState,
                    };

                    // Add to Firestore through the provider
                    await categoryProjectProvider
                        .addCategoryProject(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Proje başarıyla eklendi')),
                    );
                    setState(() {
                      projectNameController.clear();
                      startDateController.clear();
                      endDateController.clear();
                      _selectedDropdownState=null;
                    });
                  } catch (e) {
                    // Show error message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata oluştu: $e')),
                    );
                  }
                },
              ),
              TextButton(
                child: Text('İptal'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    CategoryProjectProvider categoryProjectProvider = Provider.of(context);
    categoryProjectProvider.getCategoryProjectData();

    return Responsive(
      mobile: Column(
        children: [
          InkWell(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Card(
                  child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Projeler",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    margin: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.green, // Outline border color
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
                              fontSize: 16,
                              color: Colors.green),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          "Proje Oluşur",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                ],
              )),
            ),
            onTap: _showAddRowDialogMobile,
          ),
          Expanded(
            child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of items per row
                  crossAxisSpacing: 5.0, // Horizontal spacing between items
                  mainAxisSpacing: 5.0, // Vertical spacing between items
                  //childAspectRatio: 1.1, // Width/height ratio for each item
                ),
                shrinkWrap: true,
                itemCount:
                    categoryProjectProvider.getCategoryProjectDataList.length,
                itemBuilder: (context, index) {
                  final data =
                      categoryProjectProvider.getCategoryProjectDataList[index];
                  return InkWell(
                    child: Column(
                      children: [
                        Container(
                          height: MediaQuery.of(context).size.height * 0.2,
                          child: Card(
                            margin: EdgeInsets.only(left: 10, right: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    /*Padding(
                                  padding: const EdgeInsets.only(
                                      left: 20.0, top: 25),
                                  child: Text(
                                    "Proje Adı: ",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),*/
                                    Padding(
                                      padding: const EdgeInsets.only(top: 25),
                                      child: Icon(Brandico.picasa),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 5.0, top: 25, right: 10),
                                      child: Text(
                                        "${data.categoryName?.toUpperCase()}",
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                Divider(),
                                Container(
                                  padding: const EdgeInsets.all(5.0),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                            Colors.red, // Outline border color
                                        width: 2.0, // Outline border width
                                      ),
                                      borderRadius: BorderRadius.circular(8.0)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Daha fazla bilgi",
                                        style: TextStyle(
                                            color: Colors.black, fontSize: 11),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 15.0,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward,
                                          color: Colors.black,
                                          size: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      Provider.of<MainScreenController>(context, listen: false)
                          .showDetailScreen(
                              DetailScreenType.projectDetailsByCategory,
                              params: {'categoryName': data.categoryName});
                    },
                  );
                }),
          )
        ],
      ),
      tablet: Column(
        children: [
          InkWell(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Card(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Text(
                          "Projeler",
                          style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10.0),
                        margin: const EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.green, // Outline border color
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
                                  fontSize: 16,
                                  color: Colors.green),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Proje Oluşur",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )),
            ),
            onTap: _showAddRowDialog,
          ),
          Expanded(
            child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of items per row
                  crossAxisSpacing: 5.0, // Horizontal spacing between items
                  mainAxisSpacing: 5.0, // Vertical spacing between items
                  //childAspectRatio: 1.1, // Width/height ratio for each item
                ),
                shrinkWrap: true,
                itemCount:
                categoryProjectProvider.getCategoryProjectDataList.length,
                itemBuilder: (context, index) {
                  final data =
                  categoryProjectProvider.getCategoryProjectDataList[index];
                  return InkWell(
                    child: Column(
                      children: [
                        Container(
                          height: MediaQuery.of(context).size.height * 0.2,
                          child: Card(
                            margin: EdgeInsets.only(left: 10, right: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    /*Padding(
                                  padding: const EdgeInsets.only(
                                      left: 20.0, top: 25),
                                  child: Text(
                                    "Proje Adı: ",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),*/
                                    Padding(
                                      padding: const EdgeInsets.only(top: 25),
                                      child: Icon(Brandico.picasa),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 5.0, top: 25, right: 10),
                                      child: Text(
                                        "${data.categoryName?.toUpperCase()}",
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                Divider(),
                                Container(
                                  padding: const EdgeInsets.all(5.0),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                        Colors.red, // Outline border color
                                        width: 2.0, // Outline border width
                                      ),
                                      borderRadius: BorderRadius.circular(8.0)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Daha fazla bilgi",
                                        style: TextStyle(
                                            color: Colors.black, fontSize: 11),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 15.0,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward,
                                          color: Colors.black,
                                          size: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      Provider.of<MainScreenController>(context, listen: false)
                          .showDetailScreen(
                          DetailScreenType.projectDetailsByCategory,
                          params: {'categoryName': data.categoryName});
                    },
                  );
                }),
          )
        ],
      ),
      desktop: Container(
        width: double.infinity,
        margin: EdgeInsets.all(10),
        child: Column(
          children: [
            InkWell(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Card(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Text(
                            "Projeler",
                            style:
                            TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10.0),
                          margin: const EdgeInsets.all(20.0),
                          decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.green, // Outline border color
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
                                "Proje Oluşur",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )),
              ),
              onTap: _showAddRowDialog,
            ),
            Expanded(
              child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // Number of items per row
                    crossAxisSpacing: 5.0, // Horizontal spacing between items
                    mainAxisSpacing: 5.0, // Vertical spacing between items
                    childAspectRatio: 1.1, // Width/height ratio for each item
                  ),
                  shrinkWrap: true,
                  itemCount:
                  categoryProjectProvider.getCategoryProjectDataList.length,
                  itemBuilder: (context, index) {
                    final data =
                    categoryProjectProvider.getCategoryProjectDataList[index];
                    return InkWell(
                      child: Column(
                        children: [
                          Container(
                            height: MediaQuery.of(context).size.height * 0.22,
                            width: MediaQuery.of(context).size.width * 0.26,
                            child: Card(
                              margin: EdgeInsets.only(left: 20, right: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      /*Padding(
                                    padding: const EdgeInsets.only(
                                        left: 20.0, top: 25),
                                    child: Text(
                                      "Proje Adı: ",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),*/
                                      Padding(
                                        padding: const EdgeInsets.only(top: 25),
                                        child: Icon(Brandico.picasa),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 5.0, top: 20, right: 10),
                                        child: Text(
                                          "${data.categoryName?.toUpperCase()}",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 25,
                                  ),
                                  /*SizedBox(
                                    height: 20,
                                  ),
                                  Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 15.0,
                                          ),
                                          child: Text(
                                            "Proje Durumu: ",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Spacer(),
                                        data.projectState == "Başlanmadı"
                                            ? Container(
                                                alignment: Alignment.center,
                                                margin: const EdgeInsets.only(
                                                    right: 20.0),
                                                child: Text(
                                                  "${data.projectState}",
                                                  style: TextStyle(
                                                      color: Color(0xff9E9E9E),
                                                      fontSize: 11),
                                                ),
                                              )
                                            : data.projectState == "Devam Ediyor"
                                                ? Container(
                                                    alignment: Alignment.center,
                                                    margin: const EdgeInsets.only(
                                                        right: 20.0),
                                                    child: Text(
                                                      "${data.projectState}",
                                                      style: TextStyle(
                                                          color:
                                                              Color(0xff2196F3),
                                                          fontSize: 11),
                                                    ),
                                                  )
                                                : data.projectState == "Askıda"
                                                    ? Container(
                                                        alignment:
                                                            Alignment.center,
                                                        margin:
                                                            const EdgeInsets.only(
                                                                right: 20.0),
                                                        child: Text(
                                                          "${data.projectState}",
                                                          style: TextStyle(
                                                              color: Color(
                                                                  0xffff9800),
                                                              fontSize: 11),
                                                        ),
                                                      )
                                                    : data.projectState ==
                                                            "Tamamlandı"
                                                        ? Container(
                                                            alignment:
                                                                Alignment.center,
                                                            margin:
                                                                const EdgeInsets
                                                                    .only(
                                                                    right: 20.0),
                                                            child: Text(
                                                              "${data.projectState}",
                                                              style: TextStyle(
                                                                  color: Color(
                                                                      0xff4CAF50),
                                                                  fontSize: 11),
                                                            ),
                                                          )
                                                        : data.projectState ==
                                                                "Teslim Edildi"
                                                            ? Container(
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                margin:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        right:
                                                                            20.0),
                                                                child: Text(
                                                                  "${data.projectState}",
                                                                  style: TextStyle(
                                                                      color: Color(
                                                                          0xff9C27B0),
                                                                      fontSize:
                                                                          11),
                                                                ),
                                                              )
                                                            : data.projectState ==
                                                                    "İptal Edildi"
                                                                ? Container(
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    margin: const EdgeInsets
                                                                        .only(
                                                                        right:
                                                                            20.0),
                                                                    child: Text(
                                                                      "${data.projectState}",
                                                                      style: TextStyle(
                                                                          color: Color(
                                                                              0xffF44336),
                                                                          fontSize:
                                                                              11),
                                                                    ),
                                                                  )
                                                                : Container(),
                                        /*Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.all(8.0),
                                      margin: const EdgeInsets.only(
                                          right: 20.0),
                                      decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius:
                                          BorderRadius.circular(16)),
                                      child: Text(
                                        "BAŞLANMADI",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11),
                                      ),
                                    ),*/
                                      ],
                                    ),
                                  ),
                                  Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 15.0,
                                          ),
                                          child: Text(
                                            "Başlangıç Tarihi:",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Spacer(),
                                        Container(
                                          alignment: Alignment.center,
                                          margin:
                                              const EdgeInsets.only(right: 20.0),
                                          child: Text(
                                            "${data.startDate}",
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 15.0,
                                          ),
                                          child: Text(
                                            "Bitiş Tarihi:",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Spacer(),
                                        Container(
                                          alignment: Alignment.center,
                                          margin:
                                              const EdgeInsets.only(right: 20.0),
                                          child: Text(
                                            "${data.endDate}",
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),*/
                                  Divider(),
                                  Container(
                                    padding: const EdgeInsets.all(5.0),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                          color:
                                          Colors.red, // Outline border color
                                          width: 2.0, // Outline border width
                                        ),
                                        borderRadius: BorderRadius.circular(8.0)),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Daha fazla bilgi",
                                          style: TextStyle(
                                              color: Colors.black, fontSize: 11),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 15.0,
                                          ),
                                          child: Icon(
                                            Icons.arrow_forward,
                                            color: Colors.black,
                                            size: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  /*Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(5.0),
                                              margin: EdgeInsets.only(left: 20.0),
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors
                                                        .green, // Outline border color
                                                    width:
                                                        2.0, // Outline border width
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8.0)),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 15.0, right: 15),
                                                child: Icon(
                                                  Icons.visibility_outlined,
                                                  color: Colors.green,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.all(5.0),
                                              margin: EdgeInsets.only(left: 8.0),
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors
                                                        .deepPurpleAccent, // Outline border color
                                                    width:
                                                        2.0, // Outline border width
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8.0)),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 15.0, right: 15),
                                                child: Icon(
                                                  Icons.edit_location_outlined,
                                                  color: Colors.deepPurpleAccent,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              margin: EdgeInsets.only(left: 8.0),
                                              padding: const EdgeInsets.all(5.0),
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors
                                                        .red, // Outline border color
                                                    width:
                                                        2.0, // Outline border width
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8.0)),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 15.0, right: 15),
                                                child: Icon(
                                                  Icons.delete,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),*/
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        Provider.of<MainScreenController>(context, listen: false)
                            .showDetailScreen(
                            DetailScreenType.projectDetailsByCategory,
                            params: {'categoryName': data.categoryName});
                      },
                    );
                  }),
            )
          ],
        ),
      ),
    );
  }

  // Add this method to build different previews based on file type
  Widget _buildFilePreview() {
    if (_pickedFile == null) return SizedBox();

    // For image files, show the image preview
    if (_pickedFile!.extension == '.jpg' ||
        _pickedFile!.extension == '.jpeg' ||
        _pickedFile!.extension == '.png') {
      return kIsWeb
          ? Image.memory(
              webFileBytes!,
              fit: BoxFit.contain,
              height: 70,
            )
          : Image.file(
              File(_pickedFile!.path!),
              fit: BoxFit.contain,
              height: 70,
            );
    } else {
      // For non-image files, show the icon and "Dosya Yükle" text
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insert_drive_file, size: 40),
          Text(
            "Dosya Yükle", // Always show "Dosya Yükle" instead of filename
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }
  }

  // Modify your pick method
  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'jpeg',
          'png',
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx'
        ],
      );

      if (result != null) {
        setState(() {
          _pickedFile = result.files.first;
          if (kIsWeb) {
            webFileBytes = result.files.first.bytes;
          }
        });
      } else {
        print('No file selected');
      }
    } catch (e) {
      print('Error while picking file: $e');
    }
  }

  Future<String?> _uploadFileToStorage() async {
    try {
      // Create a reference to the location you want to upload to in Firebase Storage
      final storageRef = FirebaseStorage.instance.ref().child(
          'projectFiles/${DateTime.now().millisecondsSinceEpoch}_${_pickedFile!.name}');

      // Upload the file
      if (kIsWeb) {
        // For web
        await storageRef.putData(webFileBytes!);
      } else {
        // For mobile
        await storageRef.putFile(File(_pickedFile!.path!));
      }

      // Get the download URL
      final downloadURL = await storageRef.getDownloadURL();
      return downloadURL;
    } catch (e) {
      print('Error uploading file: $e');
      return null;
    }
  }
}
