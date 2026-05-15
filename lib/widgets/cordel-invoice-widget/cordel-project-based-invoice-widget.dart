import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-project-based-invoice-provider.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:icons_flutter/icons_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:universal_html/html.dart' as html;
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show ByteData, Uint8List, rootBundle;
import 'package:http/http.dart' as http;
import '../../models/activity.dart';
import '../../models/project-based-invoice.dart';
import '../../providers/activity-provider.dart';
import '../../providers/authNotifier-provider.dart'; // For web only

class CordelProjectBasedInvoiceWidget extends StatefulWidget {
  const CordelProjectBasedInvoiceWidget({super.key});

  @override
  State<CordelProjectBasedInvoiceWidget> createState() =>
      _CordelProjectBasedInvoiceWidgetState();
}

class _CordelProjectBasedInvoiceWidgetState
    extends State<CordelProjectBasedInvoiceWidget> {
  String? _selectedDropdownPaymentMethod;
  String? _selectedDropdownState;
  String? _selectedDropdownKdvRat;
  int _currentPage = 0;
  final int _rowsPerPage = 8;
  // Change your state variables
  PlatformFile? _pickedFile;
  Uint8List? webFileBytes;
  String _searchQuery = '';
  bool isLoading = false;
  List<ProjectBasedInvoice> data = [];

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController projectNameController = TextEditingController();
    TextEditingController companyNameController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController taxNoOrTCNoController = TextEditingController();
    TextEditingController amountWithoutKDVController = TextEditingController();
    TextEditingController amountWithKDVController = TextEditingController();
    TextEditingController commentController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    void calculateAmountWithKDV() {
      // Sadece KDV oranı seçilmişse hesaplama yap
      if (_selectedDropdownKdvRat != null &&
          _selectedDropdownKdvRat!.isNotEmpty) {
        num? amountWithoutKDV = num.tryParse(amountWithoutKDVController.text);
        num? kdvRat =
            num.tryParse(_selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');

        if (amountWithoutKDV != null && kdvRat != null) {
          num amountWithKDV = amountWithoutKDV * (1 + kdvRat / 100);
          amountWithKDVController.text = amountWithKDV.toStringAsFixed(2);
        } else {
          amountWithKDVController.text = '';
        }
      } else {
        amountWithKDVController.text = '';
      }
    }

    // Sadece amountWithoutKDVController için listener ekle
    amountWithoutKDVController.addListener(calculateAmountWithKDV);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Proje Bazlı Fatura Ekle')),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Fatura No",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: invoiceNoController,
                          decoration: InputDecoration(
                            hintText: 'Fatura No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Fatura No giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Adı",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: projectNameController,
                          decoration: InputDecoration(
                            hintText: 'Proje adı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen proje adı giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Firma Ünvanı",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: companyNameController,
                          decoration: InputDecoration(
                            hintText: 'Firma Ünvanı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen firma ünvanı giriniz';
                            }
                            return null;
                          }),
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
                    Container(
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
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
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate =
                                DateFormat('dd/MM/yyyy').format(pickedDate);
                            setState(() {
                              dateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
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
                    /*Container(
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
                          Text("Vergi No/TC Kimlik No",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: taxNoOrTCNoController,
                          decoration: InputDecoration(
                            hintText: 'Vergi No/TC Kimlik No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen vergi No/TC Kimlik No fiyat giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Tutar(KDV Hariç)",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: amountWithoutKDVController,
                          decoration: InputDecoration(
                            hintText: 'Tutar(KDV Hariç) giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen tutar(KDV Hariç) giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("KDV Oranı",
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
                        value: _selectedDropdownKdvRat,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "%18",
                            child: Text("%18"),
                          ),
                          DropdownMenuItem(
                            value: "%19",
                            child: Text("%19"),
                          ),
                          DropdownMenuItem(
                            value: "%20",
                            child: Text("%20"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownKdvRat = newValue!;
                          });
                          calculateAmountWithKDV();
                        },
                        validator: (value) => value == null || value.isEmpty
                            ? 'Lüften kdv oranı seçiniz'
                            : null,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Toplam Tutar(KDV Dahil)",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: amountWithKDVController,
                          decoration: InputDecoration(
                            hintText: 'Toplam tutar(KDV Dahil) giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Toplam tutar(KDV Dahil) giriniz';
                            }
                            return null;
                          }),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Ödeme Şekli",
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
                        value: _selectedDropdownPaymentMethod,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "Nakit",
                            child: Text("Nakit"),
                          ),
                          DropdownMenuItem(
                            value: "Kredi Kartı",
                            child: Text("Kredi Kartı"),
                          ),
                          DropdownMenuItem(
                            value: "Havale",
                            child: Text("Havale"),
                          ),
                          DropdownMenuItem(
                            value: "Çek",
                            child: Text("Çek"),
                          ),
                          DropdownMenuItem(
                            value: "Senet",
                            child: Text("Senet"),
                          ),
                          DropdownMenuItem(
                            value: "Banka Kartı",
                            child: Text("Banka Kartı"),
                          ),
                          DropdownMenuItem(
                            value: "Dijital Cüzdan",
                            child: Text("Dijital Cüzdan"),
                          ),
                          DropdownMenuItem(
                            value: "Post Çeki",
                            child: Text("Post Çeki"),
                          ),
                          DropdownMenuItem(
                            value: "Kripto Para",
                            child: Text("Kripto Para"),
                          ),
                          DropdownMenuItem(
                            value: "Takas",
                            child: Text("Takas"),
                          ),
                          DropdownMenuItem(
                            value: "ÖDEME YOK",
                            child: Text("ÖDEME YOK"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownPaymentMethod = newValue!;
                          });
                          //_formKey.currentState?.validate();
                        },
                        /*validator: (value) =>
                                  value == null || value.isEmpty
                                      ? 'Lüften çalışma türü seçiniz'
                                      : null,*/
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Ödeme Durumu",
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
                            value: "Ödendi",
                            child: Text("Ödendi"),
                          ),
                          DropdownMenuItem(
                            value: "Ödenmedi",
                            child: Text("Ödenmedi"),
                          ),
                          DropdownMenuItem(
                            value: "Kısmen Ödendi",
                            child: Text("Kısmen Ödendi"),
                          ),
                          DropdownMenuItem(
                            value: "Gecikmiş",
                            child: Text("Gecikmiş"),
                          ),
                          DropdownMenuItem(
                            value: "Beklemede",
                            child: Text("Beklemede"),
                          ),
                          DropdownMenuItem(
                            value: "İade Edildi",
                            child: Text("İade Edildi"),
                          ),
                          DropdownMenuItem(
                            value: "İptal Edildi",
                            child: Text("İptal Edildi"),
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

                    Container(
                      margin: EdgeInsets.only(left: 60.0),
                      child: Row(
                        children: [
                          Text("Dosya Ekle",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold)),
                          Text("",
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
                    Container(
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                        maxLines: 3,
                        controller: commentController,
                        decoration: InputDecoration(
                          hintText: 'Açıklama giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                child: Text('Kaydet'),
                onPressed: () async {
                  // Validate required fields
                  if (invoiceNoController.text.isEmpty ||
                      projectNameController.text.isEmpty ||
                      companyNameController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      //timeController.text.isEmpty ||
                      taxNoOrTCNoController.text.isEmpty ||
                      amountWithoutKDVController.text.isEmpty ||
                      _selectedDropdownKdvRat!.isEmpty ||
                      amountWithKDVController.text.isEmpty ||
                      _selectedDropdownPaymentMethod!.isEmpty ||
                      _selectedDropdownState!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    String? fileUrl;

                    // Upload file if one was selected
                    if (_pickedFile != null) {
                      fileUrl = await _uploadFileToStorage();
                    }
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    // Get the provider
                    final projectBasedInvoiceProvider =
                        Provider.of<ProjectBasedInvoiceProvider>(context,
                            listen: false);

                    // Convert text to numbers
                    num? amountWithoutKDV =
                        num.tryParse(amountWithoutKDVController.text);
                    num? kdvRat = num.tryParse(
                        _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                    num? amountWithKDV =
                        num.tryParse(amountWithKDVController.text);

                    // Create a new invoice object with numeric values
                    final newInvoice = {
                      'invoiceNo': invoiceNoController.text ?? '',
                      'projectName': projectNameController.text ?? '',
                      'companyName': companyNameController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text, // optional: add timestamp
                      'taxNoOrTCNo': taxNoOrTCNoController.text ?? '',
                      'amountWithoutKDV': amountWithoutKDV ?? '',
                      'kdvRat': kdvRat ?? '',
                      'amountWithKDV': amountWithKDV ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'state': _selectedDropdownState ?? '',
                      'file': fileUrl ?? '',
                      'comment': commentController.text ?? '',
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: invoiceNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel Proje Bazlı Fatura Oluşturdu',
                      description:
                          '${companyNameController.text} proje bazlı fatura eklendi' ??
                              '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await projectBasedInvoiceProvider
                        .addProjectBasedInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Cordel proje bazlı faturası başarıyla eklendi')),
                    );
                    setState(() {
                      invoiceNoController.clear();
                      projectNameController.clear();
                      companyNameController.clear();
                      dateController.clear();
                      //timeController.clear();
                      taxNoOrTCNoController.clear();
                      amountWithoutKDVController.clear();
                      amountWithKDVController.clear();
                      _selectedDropdownPaymentMethod = null;
                      _selectedDropdownState = null;
                      _selectedDropdownKdvRat = null;
                      fileUrl = null;
                      _pickedFile = null;
                      commentController.clear();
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
                  setState(() {
                    invoiceNoController.clear();
                    projectNameController.clear();
                    companyNameController.clear();
                    dateController.clear();
                    //timeController.clear();
                    taxNoOrTCNoController.clear();
                    amountWithoutKDVController.clear();
                    amountWithKDVController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownState = null;
                    _selectedDropdownKdvRat = null;
                    _pickedFile = null;
                    commentController.clear();
                  });
                },
              ),
            ],
          );
        });
      },
    );
  }

  void _showAddRowDialogMobile() {
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController projectNameController = TextEditingController();
    TextEditingController companyNameController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController taxNoOrTCNoController = TextEditingController();
    TextEditingController amountWithoutKDVController = TextEditingController();
    TextEditingController amountWithKDVController = TextEditingController();
    TextEditingController commentController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    void calculateAmountWithKDV() {
      // Sadece KDV oranı seçilmişse hesaplama yap
      if (_selectedDropdownKdvRat != null &&
          _selectedDropdownKdvRat!.isNotEmpty) {
        num? amountWithoutKDV = num.tryParse(amountWithoutKDVController.text);
        num? kdvRat =
            num.tryParse(_selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');

        if (amountWithoutKDV != null && kdvRat != null) {
          num amountWithKDV = amountWithoutKDV * (1 + kdvRat / 100);
          amountWithKDVController.text = amountWithKDV.toStringAsFixed(2);
        } else {
          amountWithKDVController.text = '';
        }
      } else {
        amountWithKDVController.text = '';
      }
    }

    // Sadece amountWithoutKDVController için listener ekle
    amountWithoutKDVController.addListener(calculateAmountWithKDV);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Proje Bazlı Fatura Ekle')),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Fatura No",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: invoiceNoController,
                          decoration: InputDecoration(
                            hintText: 'Fatura No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Fatura No giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Proje Adı",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: projectNameController,
                          decoration: InputDecoration(
                            hintText: 'Proje adı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen proje adı giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Firma Ünvanı",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: companyNameController,
                          decoration: InputDecoration(
                            hintText: 'Firma Ünvanı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen firma ünvanı giriniz';
                            }
                            return null;
                          }),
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
                    Container(
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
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
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate =
                                DateFormat('dd/MM/yyyy').format(pickedDate);
                            setState(() {
                              dateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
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
                    /*Container(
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
                          Text("Vergi No/TC Kimlik No",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: taxNoOrTCNoController,
                          decoration: InputDecoration(
                            hintText: 'Vergi No/TC Kimlik No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen vergi No/TC Kimlik No fiyat giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Tutar(KDV Hariç)",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: amountWithoutKDVController,
                          decoration: InputDecoration(
                            hintText: 'Tutar(KDV Hariç) giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen tutar(KDV Hariç) giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("KDV Oranı",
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
                        value: _selectedDropdownKdvRat,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "%18",
                            child: Text("%18"),
                          ),
                          DropdownMenuItem(
                            value: "%19",
                            child: Text("%19"),
                          ),
                          DropdownMenuItem(
                            value: "%20",
                            child: Text("%20"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownKdvRat = newValue!;
                          });
                          calculateAmountWithKDV();
                        },
                        validator: (value) => value == null || value.isEmpty
                            ? 'Lüften kdv oranı seçiniz'
                            : null,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Toplam Tutar(KDV Dahil)",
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
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                          controller: amountWithKDVController,
                          decoration: InputDecoration(
                            hintText: 'Toplam tutar(KDV Dahil) giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Toplam tutar(KDV Dahil) giriniz';
                            }
                            return null;
                          }),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Ödeme Şekli",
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
                        value: _selectedDropdownPaymentMethod,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "Nakit",
                            child: Text("Nakit"),
                          ),
                          DropdownMenuItem(
                            value: "Kredi Kartı",
                            child: Text("Kredi Kartı"),
                          ),
                          DropdownMenuItem(
                            value: "Havale",
                            child: Text("Havale"),
                          ),
                          DropdownMenuItem(
                            value: "Çek",
                            child: Text("Çek"),
                          ),
                          DropdownMenuItem(
                            value: "Senet",
                            child: Text("Senet"),
                          ),
                          DropdownMenuItem(
                            value: "Banka Kartı",
                            child: Text("Banka Kartı"),
                          ),
                          DropdownMenuItem(
                            value: "Dijital Cüzdan",
                            child: Text("Dijital Cüzdan"),
                          ),
                          DropdownMenuItem(
                            value: "Post Çeki",
                            child: Text("Post Çeki"),
                          ),
                          DropdownMenuItem(
                            value: "Kripto Para",
                            child: Text("Kripto Para"),
                          ),
                          DropdownMenuItem(
                            value: "Takas",
                            child: Text("Takas"),
                          ),
                          DropdownMenuItem(
                            value: "ÖDEME YOK",
                            child: Text("ÖDEME YOK"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownPaymentMethod = newValue!;
                          });
                          //_formKey.currentState?.validate();
                        },
                        /*validator: (value) =>
                                  value == null || value.isEmpty
                                      ? 'Lüften çalışma türü seçiniz'
                                      : null,*/
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Ödeme Durumu",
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
                            value: "Ödendi",
                            child: Text("Ödendi"),
                          ),
                          DropdownMenuItem(
                            value: "Ödenmedi",
                            child: Text("Ödenmedi"),
                          ),
                          DropdownMenuItem(
                            value: "Kısmen Ödendi",
                            child: Text("Kısmen Ödendi"),
                          ),
                          DropdownMenuItem(
                            value: "Gecikmiş",
                            child: Text("Gecikmiş"),
                          ),
                          DropdownMenuItem(
                            value: "Beklemede",
                            child: Text("Beklemede"),
                          ),
                          DropdownMenuItem(
                            value: "İade Edildi",
                            child: Text("İade Edildi"),
                          ),
                          DropdownMenuItem(
                            value: "İptal Edildi",
                            child: Text("İptal Edildi"),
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

                    Container(
                      margin: EdgeInsets.only(left: 60.0),
                      child: Row(
                        children: [
                          Text("Dosya Ekle",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold)),
                          Text("",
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
                    Container(
                      margin: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: TextFormField(
                        maxLines: 3,
                        controller: commentController,
                        decoration: InputDecoration(
                          hintText: 'Açıklama giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                child: Text('Kaydet'),
                onPressed: () async {
                  // Validate required fields
                  if (invoiceNoController.text.isEmpty ||
                      projectNameController.text.isEmpty ||
                      companyNameController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      //timeController.text.isEmpty ||
                      taxNoOrTCNoController.text.isEmpty ||
                      amountWithoutKDVController.text.isEmpty ||
                      _selectedDropdownKdvRat!.isEmpty ||
                      amountWithKDVController.text.isEmpty ||
                      _selectedDropdownPaymentMethod!.isEmpty ||
                      _selectedDropdownState!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    String? fileUrl;

                    // Upload file if one was selected
                    if (_pickedFile != null) {
                      fileUrl = await _uploadFileToStorage();
                    }
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    // Get the provider
                    final projectBasedInvoiceProvider =
                        Provider.of<ProjectBasedInvoiceProvider>(context,
                            listen: false);

                    // Convert text to numbers
                    num? amountWithoutKDV =
                        num.tryParse(amountWithoutKDVController.text);
                    num? kdvRat = num.tryParse(
                        _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                    num? amountWithKDV =
                        num.tryParse(amountWithKDVController.text);

                    // Create a new invoice object with numeric values
                    final newInvoice = {
                      'invoiceNo': invoiceNoController.text ?? '',
                      'projectName': projectNameController.text ?? '',
                      'companyName': companyNameController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text, // optional: add timestamp
                      'taxNoOrTCNo': taxNoOrTCNoController.text ?? '',
                      'amountWithoutKDV': amountWithoutKDV ?? '',
                      'kdvRat': kdvRat ?? '',
                      'amountWithKDV': amountWithKDV ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'state': _selectedDropdownState ?? '',
                      'file': fileUrl ?? '',
                      'comment': commentController.text ?? '',
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: invoiceNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel Proje Bazlı Fatura Oluşturdu',
                      description:
                          '${companyNameController.text} proje bazlı fatura eklendi' ??
                              '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await projectBasedInvoiceProvider
                        .addProjectBasedInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Cordel proje bazlı faturası başarıyla eklendi')),
                    );
                    setState(() {
                      invoiceNoController.clear();
                      projectNameController.clear();
                      companyNameController.clear();
                      dateController.clear();
                      //timeController.clear();
                      taxNoOrTCNoController.clear();
                      amountWithoutKDVController.clear();
                      amountWithKDVController.clear();
                      _selectedDropdownPaymentMethod = null;
                      _selectedDropdownState = null;
                      _selectedDropdownKdvRat = null;
                      fileUrl = null;
                      _pickedFile = null;
                      commentController.clear();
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
                  setState(() {
                    invoiceNoController.clear();
                    projectNameController.clear();
                    companyNameController.clear();
                    dateController.clear();
                    //timeController.clear();
                    taxNoOrTCNoController.clear();
                    amountWithoutKDVController.clear();
                    amountWithKDVController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownState = null;
                    _selectedDropdownKdvRat = null;
                    _pickedFile = null;
                    commentController.clear();
                  });
                },
              ),
            ],
          );
        });
      },
    );
  }

  List<ProjectBasedInvoice> _filterData(List<ProjectBasedInvoice> data) {
    if (_searchQuery.isEmpty) {
      return data;
    }
    return data.where((invoice) {
      return invoice.invoiceNo!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.projectName!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.date!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          invoice.companyName!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.taxNoOrTCNo!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.methodOfPayment!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.state!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          invoice.amountWithKDV!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      // Add more fields as needed
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    ProjectBasedInvoiceProvider projectBasedInvoiceProvider =
        Provider.of(context);
    projectBasedInvoiceProvider.getProjectBasedInvoiceData();
    final authNotifier = Provider.of<AuthNotifier>(context);

    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      projectBasedInvoiceProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView =
        projectBasedInvoiceProvider.canViewCordelProjectBasedInvoice;
    final canCreate =
        projectBasedInvoiceProvider.canCreateCordelProjectBasedInvoice;
    final canEdit =
        projectBasedInvoiceProvider.canEditCordelProjectBasedInvoice;
    final canDelete =
        projectBasedInvoiceProvider.canDeleteCordelProjectBasedInvoice;

    // Filter the data
    final filteredData =
        _filterData(projectBasedInvoiceProvider.getProjectBasedInvoiceDataList);

    // Calculate pagination
    final totalPages = (filteredData.length / _rowsPerPage).ceil();
    final startIndex = _currentPage * _rowsPerPage;
    final endIndex = startIndex + _rowsPerPage;
    final paginatedData = filteredData.sublist(
      startIndex,
      endIndex > filteredData.length ? filteredData.length : endIndex,
    );
    return Responsive(
      mobile: Container(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    "Proje Bazlı Fatura",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.green,
                        width: 2.0,
                      ),
                      borderRadius: BorderRadius.circular(0)),
                  child: Row(
                    children: [
                      /*Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: MaterialButton(
                            color: Colors.grey,
                            padding: EdgeInsets.all(15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(Icons.print, color: Colors.white),
                                Text("Yazdır",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.white)),
                              ],
                            ),
                            onPressed: () async {
                              // Show loading indicator
                              setState(() {
                                isLoading = true;
                              });
                              try {
                                // Load both regular and bold fonts
                                final robotoRegularData = await rootBundle
                                    .load("assets/fonts/Roboto-Regular.ttf");
                                final robotoBoldData = await rootBundle
                                    .load("assets/fonts/Roboto-Bold.ttf");

                                final robotoRegular =
                                pw.Font.ttf(robotoRegularData);
                                final robotoBold = pw.Font.ttf(robotoBoldData);

                                final pdf = pw.Document();
                                final ByteData imageData1 = await rootBundle
                                    .load('assets/codel_energy.png');
                                final Uint8List imageBytes1 =
                                imageData1.buffer.asUint8List();

                                // Get the current filtered data
                                final projectProvider =
                                Provider.of<ProjectProvider>(context,
                                    listen: false);
                                final filteredData = _filterData(
                                    projectProvider
                                        .getProjectDataList);

                                pdf.addPage(
                                  pw.MultiPage(
                                    pageFormat: PdfPageFormat.a3,
                                    margin: pw.EdgeInsets.all(20),
                                    header: (context) {
                                      return pw.Container(
                                        width: double.infinity,
                                        height: 100,
                                        alignment: pw.Alignment.center,
                                        child: pw.Image(
                                            pw.MemoryImage(imageBytes1)),
                                      );
                                    },
                                    build: (pw.Context context) {
                                      return [
                                        pw.SizedBox(height: 40),
                                        pw.Center(
                                          child: pw.Text(
                                            "PROJE LİSTESİ",
                                            textAlign: pw.TextAlign.center,
                                            style: pw.TextStyle(
                                                font: robotoBold,
                                                fontSize: 12.0,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        ),
                                        ..._buildPdfDataTableChunks(
                                            robotoRegular, filteredData),
                                      ];
                                    },
                                    /*footer: (pw.Context context) {
                                          return pw.Container(
                                            width: double.infinity,
                                            height: 200,
                                            child: pw.Image(
                                                pw.MemoryImage(imageBytes2)),
                                          );
                                        },*/
                                  ),
                                );

                                final bytes = await pdf.save();
                                final blob =
                                html.Blob([bytes], 'application/pdf');
                                final url =
                                html.Url.createObjectUrlFromBlob(blob);

                                // Open the PDF in a new tab
                                html.window.open(url, '_blank');

                                // Optionally, revoke the object URL after some delay to free up resources
                                Future.delayed(const Duration(seconds: 5), () {
                                  html.Url.revokeObjectUrl(url);
                                });

                                // Set isLoading to false to stop the loading indicator
                                setState(() {
                                  isLoading = false;
                                });
                              } catch (error) {
                                // Handle the error, e.g., display an error message to the user
                                print('Error: $error');
                                // Set isLoading to false to stop the loading indicator
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            }),
                      ),*/
                      canCreate
                          ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InkWell(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.add,
                                        color: Colors.green,
                                        size: 12,
                                      ),
                                      Text("Satır Ekle",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: Colors.green)),
                                    ],
                                  ),
                                  onTap: _showAddRowDialogMobile),
                            )
                          : SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
            Container(
              margin: EdgeInsets.all(10.0),
              //padding: EdgeInsets.only(left: 8.0),
              //width: MediaQuery.of(context).size.width * 0.4,
              child: TextFormField(
                //controller: quantityController,
                decoration: InputDecoration(
                    hintText: 'Ara...',
                    hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: Icon(Icons.search)),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1),
                  ),
                  child: Container(
                    color: Colors.grey[200],
                    //height: MediaQuery.of(context).size.height * 0.17,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First row - "Toplam Birim Fiyat"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              alignment: Alignment.topLeft,
                              padding: EdgeInsets.only(left: 10, top: 10),
                              child: Text('Toplam Tutar(KDV Hariç)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.topRight,
                              padding: EdgeInsets.only(right: 10, top: 10),
                              child: Text(
                                "= ${projectBasedInvoiceProvider.getAmountWithoutKDV()} TL",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10), // Add space between rows
                        // Second row - "Toplam Miktar"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              alignment: Alignment.topLeft,
                              padding: EdgeInsets.only(left: 10),
                              child: Text('Toplam KDV Oranı',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.topRight,
                              padding: EdgeInsets.only(right: 10),
                              child: Text(
                                "= %${projectBasedInvoiceProvider.getKdvRat()}",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10), // Add space between rows
                        // Third row - "Toplam Tutar(KDV Dahil)"
                        Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.red,
                              width: 2.0,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                alignment: Alignment.topLeft,
                                //padding: EdgeInsets.only(left: 20),
                                child: Text('Toplam Tutar(KDV Dahil)',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 8)),
                              ),
                              // Amount cell
                              Container(
                                alignment: Alignment.topRight,
                                padding: EdgeInsets.only(right: 10),
                                child: Text(
                                  "= ${projectBasedInvoiceProvider.getAmountWithKDV()}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 8),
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
            SizedBox(
              height: 10,
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.only(left: 10, right: 10),
                width: double.infinity,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width * 0.9,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns:
                          _getDataColumnsMobile(), // Get columns for the current chunk
                      rows: List.generate(
                        paginatedData.length,
                        (index) {
                          final data = paginatedData[index];
                          return DataRow(cells: [
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.invoiceNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.invoiceNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.projectName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.projectName}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.companyName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.companyName}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            /*DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.season}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.season}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),*/
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.date}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.date}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            /*DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.createdAt}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.createdAt}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),*/
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.taxNoOrTCNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.taxNoOrTCNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.amountWithoutKDV}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.amountWithoutKDV}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.kdvRat}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '%${data.kdvRat}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.amountWithKDV}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.amountWithKDV}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.methodOfPayment}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.methodOfPayment}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            data.state == "Ödendi"
                                ? DataCell(Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('${data.state}',
                                          style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 8)),
                                      Icon(
                                        Icons.check_box,
                                        color: Colors.green,
                                        size: 15,
                                      )
                                    ],
                                  ))
                                : data.state == "Ödenmedi"
                                    ? DataCell(Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text('${data.state}',
                                              style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 8)),
                                          Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                            size: 15,
                                          )
                                        ],
                                      ))
                                    : data.state == "Kısmen Ödendi"
                                        ? DataCell(Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text('${data.state}',
                                                  style: TextStyle(
                                                      color: Colors.orange,
                                                      fontSize: 8)),
                                              Icon(
                                                Icons.money_off_csred_outlined,
                                                color: Colors.orange,
                                                size: 15,
                                              )
                                            ],
                                          ))
                                        : data.state == "Gecikmiş"
                                            ? DataCell(Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text('${data.state}',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.deepOrange,
                                                          fontSize: 8)),
                                                  Icon(
                                                    Icons.warning,
                                                    color: Colors.deepOrange,
                                                    size: 15,
                                                  )
                                                ],
                                              ))
                                            : data.state == "Beklemede"
                                                ? DataCell(Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text('${data.state}',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.amber,
                                                              fontSize: 8)),
                                                      Icon(
                                                        Icons.hourglass_empty,
                                                        color: Colors.amber,
                                                        size: 15,
                                                      )
                                                    ],
                                                  ))
                                                : data.state == "İade Edildi	"
                                                    ? DataCell(Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text('${data.state}',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .blueGrey,
                                                                  fontSize: 8)),
                                                          Icon(
                                                            Icons.undo,
                                                            color:
                                                                Colors.blueGrey,
                                                            size: 15,
                                                          )
                                                        ],
                                                      ))
                                                    : DataCell(Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            '${data.state}',
                                                            style: TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontSize: 8),
                                                          ),
                                                          Icon(
                                                            Icons.block,
                                                            color: Colors.grey,
                                                            size: 15,
                                                          )
                                                        ],
                                                      )),
                            DataCell(
                              Center(
                                child: data.file != null &&
                                        data.file!.isNotEmpty
                                    ? InkWell(
                                        onTap: () {
                                          _openFile(data.file!);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              MaterialCommunityIcons.file_pdf,
                                              color: Colors.red,
                                              size: 15,
                                            ),
                                            SizedBox(width: 3),
                                            //Icon(Icons.visibility_outlined, color: Colors.blue),
                                          ],
                                        ),
                                      )
                                    : Text(
                                        "No file",
                                        style: TextStyle(fontSize: 8),
                                      ),
                              ),
                            ),
                            DataCell(
                              Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.comment}',
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: 150),
                                  padding: EdgeInsets.all(6.0),
                                  child: Center(
                                    child: Text(
                                      '${data.comment}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              canEdit
                                  ? Center(
                                      child: IconButton(
                                        icon: Icon(
                                          FontAwesomeIcons.edit,
                                          color: Colors.blue,
                                          size: 15,
                                        ),
                                        onPressed: () =>
                                            _showEditDialog(context, data),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                            DataCell(
                              canDelete
                                  ? Center(
                                      child: InkWell(
                                        onTap: () => _confirmDelete(
                                            context, data.invoiceNo!),
                                        child: Icon(
                                          CupertinoIcons.delete,
                                          color: Colors.red,
                                          size: 15,
                                        ),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ]);
                        },
                      ), // Get rows for the current chunk
                      columnSpacing: 10.0,
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          color: Colors.black,
                          width: 1,
                        ),
                        verticalInside: BorderSide(
                          color: Colors.black,
                          width: 1,
                        ),
                      ),
                      dataRowHeight: 30, // Row height
                      showBottomBorder: true,
                      headingTextStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 8),
                      headingRowHeight: 25,
                      headingRowColor: MaterialStateProperty.resolveWith(
                          (states) => Colors.green),
                      dataRowColor: MaterialStateProperty.resolveWith(
                        (states) => Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed Total Row (using Container instead of DataTable)
            SizedBox(
              height: 15,
            ),
            // Pagination controls
            if (filteredData.length > _rowsPerPage)
              Container(
                padding: EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      color: Colors.white,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back),
                        onPressed: _currentPage > 0
                            ? () {
                                setState(() {
                                  _currentPage--;
                                });
                              }
                            : null,
                      ),
                    ),
                    SizedBox(width: 8.0),
                    Text(
                      'Page ${_currentPage + 1} of $totalPages',
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(width: 8.0),
                    Container(
                      color: Colors.white,
                      margin: EdgeInsets.only(right: 10),
                      child: IconButton(
                        icon: Icon(Icons.arrow_forward),
                        onPressed: _currentPage < totalPages - 1
                            ? () {
                                setState(() {
                                  _currentPage++;
                                });
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      tablet: Container(
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Proje Bazlı Fatura",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4.0),
                    margin: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.green, // Outline border color
                          width: 2.0, // Outline border width
                        ),
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        /*Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: MaterialButton(
                              color: Colors.grey,
                              padding: EdgeInsets.all(15.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.print,
                                    color: Colors.white,
                                  ),
                                  Text(
                                    "Yazdır",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                              onPressed: () async {
                                // Show loading indicator
                                setState(() {
                                  isLoading = true;
                                });
                                try {
                                  // Load both regular and bold fonts
                                  final robotoRegularData = await rootBundle
                                      .load("assets/fonts/Roboto-Regular.ttf");
                                  final robotoBoldData = await rootBundle
                                      .load("assets/fonts/Roboto-Bold.ttf");

                                  final robotoRegular =
                                      pw.Font.ttf(robotoRegularData);
                                  final robotoBold = pw.Font.ttf(robotoBoldData);

                                  final pdf = pw.Document();
                                  final ByteData imageData1 = await rootBundle
                                      .load('assets/codel_energy.png');
                                  final Uint8List imageBytes1 =
                                      imageData1.buffer.asUint8List();

                                  // Get the current filtered data
                                  final projectBasedInvoiceProvider =
                                      Provider.of<ProjectBasedInvoiceProvider>(
                                          context,
                                          listen: false);
                                  final filteredData = _filterData(
                                      projectBasedInvoiceProvider
                                          .getProjectBasedInvoiceDataList);

                                  pdf.addPage(
                                    pw.MultiPage(
                                      pageFormat: PdfPageFormat.a3,
                                      margin: pw.EdgeInsets.all(20),
                                      header: (context) {
                                        return pw.Container(
                                          width: double.infinity,
                                          height: 100,
                                          alignment: pw.Alignment.center,
                                          child: pw.Image(
                                              pw.MemoryImage(imageBytes1)),
                                        );
                                      },
                                      build: (pw.Context context) {
                                        return [
                                          pw.SizedBox(height: 40),
                                          pw.Center(
                                            child: pw.Text(
                                              "PROJE BAZLI FATURA LİSTESİ",
                                              textAlign: pw.TextAlign.center,
                                              style: pw.TextStyle(
                                                  font: robotoBold,
                                                  fontSize: 12.0,
                                                  fontWeight: pw.FontWeight.bold),
                                            ),
                                          ),
                                          ..._buildPdfDataTableChunks(
                                              robotoRegular, filteredData),

                                          // Fixed Total Row (using Container instead of DataTable)
                                          pw.Row(
                                            mainAxisAlignment:
                                                pw.MainAxisAlignment.end,
                                            children: [
                                              pw.Container(
                                                margin: pw.EdgeInsets.symmetric(
                                                    horizontal: 10),
                                                decoration: pw.BoxDecoration(
                                                  border: pw.Border.all(
                                                      color: PdfColors.black,
                                                      width: 1),
                                                ),
                                                child: pw.Container(
                                                  color: PdfColors.grey,
                                                  child: pw.Row(
                                                    children: [
                                                      // Use a Column to stack the rows vertically
                                                      pw.Column(
                                                        mainAxisAlignment: pw
                                                            .MainAxisAlignment
                                                            .center,
                                                        crossAxisAlignment: pw
                                                            .CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          // First row - "Toplam Birim Fiyat"
                                                          pw.Row(
                                                            children: [
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                width:
                                                                    200, // Fixed width for alignment
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        left: 10,
                                                                        top: 10),
                                                                child: pw.Text(
                                                                    'Toplam Tutar(KDV Hariç)',
                                                                    style: pw.TextStyle(
                                                                        fontWeight: pw
                                                                            .FontWeight
                                                                            .bold,
                                                                        font:
                                                                            robotoBold,
                                                                        fontSize:
                                                                            10)),
                                                              ),
                                                              pw.SizedBox(
                                                                  width: 15.0),
                                                              // Amount cell
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            20),
                                                                child: pw.Text(
                                                                  "= ${projectBasedInvoiceProvider.getAmountWithoutKDV()}",
                                                                  style: pw.TextStyle(
                                                                      fontWeight: pw
                                                                          .FontWeight
                                                                          .bold,
                                                                      font:
                                                                          robotoBold,
                                                                      fontSize:
                                                                          10),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          pw.SizedBox(
                                                              height:
                                                                  10), // Add space between rows

                                                          // Second row - "Toplam Miktar"
                                                          pw.Row(
                                                            children: [
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                width:
                                                                    200, // Fixed width for alignment
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        left: 10),
                                                                child: pw.Text(
                                                                    'Toplam KDV Oranı',
                                                                    style: pw.TextStyle(
                                                                        fontWeight: pw
                                                                            .FontWeight
                                                                            .bold,
                                                                        font:
                                                                            robotoBold,
                                                                        fontSize:
                                                                            10)),
                                                              ),
                                                              pw.SizedBox(
                                                                  width: 15.0),
                                                              // Amount cell
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            20),
                                                                child: pw.Text(
                                                                  "= %${projectBasedInvoiceProvider.getKdvRat()}",
                                                                  style: pw.TextStyle(
                                                                      fontWeight: pw
                                                                          .FontWeight
                                                                          .bold,
                                                                      font:
                                                                          robotoBold,
                                                                      fontSize:
                                                                          10),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          pw.SizedBox(
                                                              height:
                                                                  10), // Add space between rows

                                                          // Third row - "Toplam Tutar(KDV Dahil)"
                                                          pw.Row(
                                                            children: [
                                                              pw.Container(
                                                                padding:
                                                                    pw.EdgeInsets
                                                                        .all(10),
                                                                margin:
                                                                    pw.EdgeInsets
                                                                        .all(10),
                                                                decoration: pw
                                                                    .BoxDecoration(
                                                                  border: pw
                                                                      .Border.all(
                                                                    color:
                                                                        PdfColors
                                                                            .red,
                                                                    width: 2.0,
                                                                  ),
                                                                ),
                                                                child: pw.Row(
                                                                  children: [
                                                                    pw.Container(
                                                                      alignment: pw
                                                                          .Alignment
                                                                          .centerLeft,
                                                                      width:
                                                                          200, // Fixed width for alignment
                                                                      padding: pw
                                                                              .EdgeInsets
                                                                          .only(
                                                                              left:
                                                                                  10),
                                                                      child: pw.Text(
                                                                          'Toplam Tutar(KDV Dahil)',
                                                                          style: pw.TextStyle(
                                                                              fontWeight: pw
                                                                                  .FontWeight.bold,
                                                                              font:
                                                                                  robotoBold,
                                                                              fontSize:
                                                                                  10)),
                                                                    ),
                                                                    pw.SizedBox(
                                                                        width:
                                                                            15.0),
                                                                    // Amount cell
                                                                    pw.Container(
                                                                      alignment: pw
                                                                          .Alignment
                                                                          .centerLeft,
                                                                      padding: pw
                                                                              .EdgeInsets
                                                                          .only(
                                                                              right:
                                                                                  10),
                                                                      child:
                                                                          pw.Text(
                                                                        "= ${projectBasedInvoiceProvider.getAmountWithKDV()}",
                                                                        style: pw.TextStyle(
                                                                            fontWeight: pw
                                                                                .FontWeight
                                                                                .bold,
                                                                            font:
                                                                                robotoBold,
                                                                            fontSize:
                                                                                10),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ];
                                      },
                                      /*footer: (pw.Context context) {
                                            return pw.Container(
                                              width: double.infinity,
                                              height: 200,
                                              child: pw.Image(
                                                  pw.MemoryImage(imageBytes2)),
                                            );
                                          },*/
                                    ),
                                  );

                                  final bytes = await pdf.save();
                                  final blob =
                                      html.Blob([bytes], 'application/pdf');
                                  final url =
                                      html.Url.createObjectUrlFromBlob(blob);

                                  // Open the PDF in a new tab
                                  html.window.open(url, '_blank');

                                  // Optionally, revoke the object URL after some delay to free up resources
                                  Future.delayed(const Duration(seconds: 5), () {
                                    html.Url.revokeObjectUrl(url);
                                  });

                                  // Set isLoading to false to stop the loading indicator
                                  setState(() {
                                    isLoading = false;
                                  });
                                } catch (error) {
                                  // Handle the error, e.g., display an error message to the user
                                  print('Error: $error');
                                  // Set isLoading to false to stop the loading indicator
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                              }),
                        ),*/
                        canCreate
                            ? Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: MaterialButton(
                                    color: Colors.lightBlue,
                                    padding: EdgeInsets.all(15.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.add,
                                          color: Colors.white,
                                        ),
                                        Text(
                                          "Satır Ekle",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Colors.white),
                                        ),
                                      ],
                                    ),
                                    onPressed: _showAddRowDialog),
                              )
                            : SizedBox.shrink(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  margin: EdgeInsets.all(10.0),
                  padding: EdgeInsets.only(left: 8.0),
                  width: MediaQuery.of(context).size.width * 0.4,
                  decoration: BoxDecoration(color: Colors.white),
                  child: TextFormField(
                    //controller: quantityController,
                    decoration: InputDecoration(
                        hintText: 'Ara...',
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                        suffixIcon: Icon(Icons.search)),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.only(left: 10, right: 10),
                width: double.infinity,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width * 0.9,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns:
                          _getDataColumnsForChunk(), // Get columns for the current chunk
                      rows: List.generate(
                        paginatedData.length,
                        (index) {
                          final data = paginatedData[index];
                          return DataRow(cells: [
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.invoiceNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.invoiceNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.projectName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.projectName}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.companyName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.companyName}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            /*DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.season}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.season}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),*/
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.date}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.date}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            /*DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.createdAt}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.createdAt}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 11),
                                        ))))),*/
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.taxNoOrTCNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.taxNoOrTCNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.amountWithoutKDV}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.amountWithoutKDV}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.kdvRat}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '%${data.kdvRat}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.amountWithKDV}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.amountWithKDV}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.methodOfPayment}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.methodOfPayment}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),
                            data.state == "Ödendi"
                                ? DataCell(Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('${data.state}',
                                          style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 11)),
                                      Icon(
                                        Icons.check_box,
                                        color: Colors.green,
                                      )
                                    ],
                                  ))
                                : data.state == "Ödenmedi"
                                    ? DataCell(Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text('${data.state}',
                                              style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 11)),
                                          Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                          )
                                        ],
                                      ))
                                    : data.state == "Kısmen Ödendi"
                                        ? DataCell(Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text('${data.state}',
                                                  style: TextStyle(
                                                      color: Colors.orange,
                                                      fontSize: 11)),
                                              Icon(
                                                Icons.money_off_csred_outlined,
                                                color: Colors.orange,
                                              )
                                            ],
                                          ))
                                        : data.state == "Gecikmiş"
                                            ? DataCell(Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text('${data.state}',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.deepOrange,
                                                          fontSize: 11)),
                                                  Icon(
                                                    Icons.warning,
                                                    color: Colors.deepOrange,
                                                  )
                                                ],
                                              ))
                                            : data.state == "Beklemede"
                                                ? DataCell(Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text('${data.state}',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.amber,
                                                              fontSize: 11)),
                                                      Icon(
                                                        Icons.hourglass_empty,
                                                        color: Colors.amber,
                                                      )
                                                    ],
                                                  ))
                                                : data.state == "İade Edildi	"
                                                    ? DataCell(Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text('${data.state}',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .blueGrey,
                                                                  fontSize:
                                                                      11)),
                                                          Icon(
                                                            Icons.undo,
                                                            color:
                                                                Colors.blueGrey,
                                                          )
                                                        ],
                                                      ))
                                                    : DataCell(Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            '${data.state}',
                                                            style: TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontSize: 11),
                                                          ),
                                                          Icon(
                                                            Icons.block,
                                                            color: Colors.grey,
                                                          )
                                                        ],
                                                      )),
                            DataCell(
                              Center(
                                child: data.file != null &&
                                        data.file!.isNotEmpty
                                    ? InkWell(
                                        onTap: () {
                                          _openFile(data.file!);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              MaterialCommunityIcons.file_pdf,
                                              color: Colors.red,
                                              size: 30,
                                            ),
                                            SizedBox(width: 3),
                                            //Icon(Icons.visibility_outlined, color: Colors.blue),
                                          ],
                                        ),
                                      )
                                    : Text("No file"),
                              ),
                            ),
                            DataCell(
                              Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.comment}',
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: 150),
                                  padding: EdgeInsets.all(6.0),
                                  child: Center(
                                    child: Text(
                                      '${data.comment}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              canEdit
                                  ? Center(
                                      child: IconButton(
                                        icon: Icon(FontAwesomeIcons.edit,
                                            color: Colors.blue),
                                        onPressed: () =>
                                            _showEditDialog(context, data),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                            DataCell(
                              canDelete
                                  ? Center(
                                      child: InkWell(
                                        onTap: () => _confirmDelete(
                                            context, data.invoiceNo!),
                                        child: Icon(CupertinoIcons.delete,
                                            color: Colors.red),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ]);
                        },
                      ), // Get rows for the current chunk
                      columnSpacing: 2.0,
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          color: Colors.black,
                          width: 1,
                        ),
                        verticalInside: BorderSide(
                          color: Colors.black,
                          width: 1,
                        ),
                      ),
                      dataRowHeight: 40, // Row height
                      showBottomBorder: true,
                      headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      headingRowHeight: 35,
                      headingRowColor: MaterialStateProperty.resolveWith(
                          (states) => Colors.green),
                      dataRowColor: MaterialStateProperty.resolveWith(
                        (states) => Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed Total Row (using Container instead of DataTable)
            SizedBox(
              height: 15,
            ),
            // Pagination controls
            if (filteredData.length > _rowsPerPage)
              Container(
                padding: EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      color: Colors.white,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back),
                        onPressed: _currentPage > 0
                            ? () {
                                setState(() {
                                  _currentPage--;
                                });
                              }
                            : null,
                      ),
                    ),
                    SizedBox(width: 8.0),
                    Text(
                      'Page ${_currentPage + 1} of $totalPages',
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(width: 8.0),
                    Container(
                      color: Colors.white,
                      margin: EdgeInsets.only(right: 10),
                      child: IconButton(
                        icon: Icon(Icons.arrow_forward),
                        onPressed: _currentPage < totalPages - 1
                            ? () {
                                setState(() {
                                  _currentPage++;
                                });
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(
              height: 15,
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1),
              ),
              child: Container(
                color: Colors.grey[200],
                height: MediaQuery.of(context).size.height * 0.22,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // First row - "Toplam Birim Fiyat"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          alignment: Alignment.topLeft,
                          padding: EdgeInsets.only(left: 20),
                          child: Text('Toplam Tutar(KDV Hariç)',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                        // Amount cell
                        Container(
                          alignment: Alignment.topRight,
                          padding: EdgeInsets.only(right: 20),
                          child: Text(
                            "= ${projectBasedInvoiceProvider.getAmountWithoutKDV()} TL",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10), // Add space between rows
                    // Second row - "Toplam Miktar"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          alignment: Alignment.topLeft,
                          padding: EdgeInsets.only(left: 20),
                          child: Text('Toplam KDV Oranı',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                        // Amount cell
                        Container(
                          alignment: Alignment.topRight,
                          padding: EdgeInsets.only(right: 20),
                          child: Text(
                            "= %${projectBasedInvoiceProvider.getKdvRat()}",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10), // Add space between rows
                    // Third row - "Toplam Tutar(KDV Dahil)"
                    Container(
                      padding: EdgeInsets.all(10),
                      margin: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.red,
                          width: 2.0,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            alignment: Alignment.topLeft,
                            //padding: EdgeInsets.only(left: 20),
                            child: Text('Toplam Tutar(KDV Dahil)',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.topRight,
                            padding: EdgeInsets.only(right: 20),
                            child: Text(
                              "= ${projectBasedInvoiceProvider.getAmountWithKDV()}",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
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
      ),
      desktop: Container(
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Proje Bazlı Fatura",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4.0),
                    margin: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.green, // Outline border color
                          width: 2.0, // Outline border width
                        ),
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: MaterialButton(
                              color: Colors.grey,
                              padding: EdgeInsets.all(15.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.print,
                                    color: Colors.white,
                                  ),
                                  Text(
                                    "Yazdır",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                              onPressed: () async {
                                // Show loading indicator
                                setState(() {
                                  isLoading = true;
                                });
                                try {
                                  // Load both regular and bold fonts
                                  final robotoRegularData = await rootBundle
                                      .load("assets/fonts/Roboto-Regular.ttf");
                                  final robotoBoldData = await rootBundle
                                      .load("assets/fonts/Roboto-Bold.ttf");

                                  final robotoRegular =
                                      pw.Font.ttf(robotoRegularData);
                                  final robotoBold =
                                      pw.Font.ttf(robotoBoldData);

                                  final pdf = pw.Document();
                                  final ByteData imageData1 = await rootBundle
                                      .load('assets/codel_energy.png');
                                  final Uint8List imageBytes1 =
                                      imageData1.buffer.asUint8List();

                                  // Get the current filtered data
                                  final projectBasedInvoiceProvider =
                                      Provider.of<ProjectBasedInvoiceProvider>(
                                          context,
                                          listen: false);
                                  final filteredData = _filterData(
                                      projectBasedInvoiceProvider
                                          .getProjectBasedInvoiceDataList);

                                  pdf.addPage(
                                    pw.MultiPage(
                                      pageFormat: PdfPageFormat.a4,
                                      margin: pw.EdgeInsets.all(20),
                                      header: (context) {
                                        return pw.Container(
                                          width: double.infinity,
                                          height: 100,
                                          alignment: pw.Alignment.center,
                                          child: pw.Image(
                                              pw.MemoryImage(imageBytes1)),
                                        );
                                      },
                                      build: (pw.Context context) {
                                        return [
                                          pw.SizedBox(height: 40),
                                          pw.Center(
                                            child: pw.Text(
                                              "PROJE BAZLI FATURA LİSTESİ",
                                              textAlign: pw.TextAlign.center,
                                              style: pw.TextStyle(
                                                  font: robotoBold,
                                                  fontSize: 12.0,
                                                  fontWeight:
                                                      pw.FontWeight.bold),
                                            ),
                                          ),
                                          ..._buildPdfDataTableChunks(
                                              robotoRegular, filteredData),

                                          // Fixed Total Row (using Container instead of DataTable)
                                          pw.Row(
                                            mainAxisAlignment:
                                                pw.MainAxisAlignment.end,
                                            children: [
                                              pw.Container(
                                                margin: pw.EdgeInsets.symmetric(
                                                    horizontal: 10),
                                                decoration: pw.BoxDecoration(
                                                  border: pw.Border.all(
                                                      color: PdfColors.black,
                                                      width: 1),
                                                ),
                                                child: pw.Container(
                                                  color: PdfColors.grey,
                                                  child: pw.Row(
                                                    children: [
                                                      // Use a Column to stack the rows vertically
                                                      pw.Column(
                                                        mainAxisAlignment: pw
                                                            .MainAxisAlignment
                                                            .center,
                                                        crossAxisAlignment: pw
                                                            .CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          // First row - "Toplam Birim Fiyat"
                                                          pw.Row(
                                                            children: [
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                width:
                                                                    200, // Fixed width for alignment
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        left:
                                                                            10,
                                                                        top:
                                                                            10),
                                                                child: pw.Text(
                                                                    'Toplam Tutar(KDV Hariç)',
                                                                    style: pw.TextStyle(
                                                                        fontWeight: pw
                                                                            .FontWeight
                                                                            .bold,
                                                                        font:
                                                                            robotoBold,
                                                                        fontSize:
                                                                            10)),
                                                              ),
                                                              pw.SizedBox(
                                                                  width: 15.0),
                                                              // Amount cell
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            20),
                                                                child: pw.Text(
                                                                  "= ${projectBasedInvoiceProvider.getAmountWithoutKDV()}",
                                                                  style: pw.TextStyle(
                                                                      fontWeight: pw
                                                                          .FontWeight
                                                                          .bold,
                                                                      font:
                                                                          robotoBold,
                                                                      fontSize:
                                                                          10),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          pw.SizedBox(
                                                              height:
                                                                  10), // Add space between rows

                                                          // Second row - "Toplam Miktar"
                                                          pw.Row(
                                                            children: [
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                width:
                                                                    200, // Fixed width for alignment
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        left:
                                                                            10),
                                                                child: pw.Text(
                                                                    'Toplam KDV Oranı',
                                                                    style: pw.TextStyle(
                                                                        fontWeight: pw
                                                                            .FontWeight
                                                                            .bold,
                                                                        font:
                                                                            robotoBold,
                                                                        fontSize:
                                                                            10)),
                                                              ),
                                                              pw.SizedBox(
                                                                  width: 15.0),
                                                              // Amount cell
                                                              pw.Container(
                                                                alignment: pw
                                                                    .Alignment
                                                                    .centerLeft,
                                                                padding: pw
                                                                        .EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            20),
                                                                child: pw.Text(
                                                                  "= %${projectBasedInvoiceProvider.getKdvRat()}",
                                                                  style: pw.TextStyle(
                                                                      fontWeight: pw
                                                                          .FontWeight
                                                                          .bold,
                                                                      font:
                                                                          robotoBold,
                                                                      fontSize:
                                                                          10),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          pw.SizedBox(
                                                              height:
                                                                  10), // Add space between rows

                                                          // Third row - "Toplam Tutar(KDV Dahil)"
                                                          pw.Row(
                                                            children: [
                                                              pw.Container(
                                                                padding:
                                                                    pw.EdgeInsets
                                                                        .all(
                                                                            10),
                                                                margin:
                                                                    pw.EdgeInsets
                                                                        .all(
                                                                            10),
                                                                decoration: pw
                                                                    .BoxDecoration(
                                                                  border:
                                                                      pw.Border
                                                                          .all(
                                                                    color:
                                                                        PdfColors
                                                                            .red,
                                                                    width: 2.0,
                                                                  ),
                                                                ),
                                                                child: pw.Row(
                                                                  children: [
                                                                    pw.Container(
                                                                      alignment: pw
                                                                          .Alignment
                                                                          .centerLeft,
                                                                      width:
                                                                          200, // Fixed width for alignment
                                                                      padding: pw
                                                                              .EdgeInsets
                                                                          .only(
                                                                              left: 10),
                                                                      child: pw.Text(
                                                                          'Toplam Tutar(KDV Dahil)',
                                                                          style: pw.TextStyle(
                                                                              fontWeight: pw.FontWeight.bold,
                                                                              font: robotoBold,
                                                                              fontSize: 10)),
                                                                    ),
                                                                    pw.SizedBox(
                                                                        width:
                                                                            15.0),
                                                                    // Amount cell
                                                                    pw.Container(
                                                                      alignment: pw
                                                                          .Alignment
                                                                          .centerLeft,
                                                                      padding: pw
                                                                              .EdgeInsets
                                                                          .only(
                                                                              right: 10),
                                                                      child: pw
                                                                          .Text(
                                                                        "= ${projectBasedInvoiceProvider.getAmountWithKDV()}",
                                                                        style: pw.TextStyle(
                                                                            fontWeight: pw
                                                                                .FontWeight.bold,
                                                                            font:
                                                                                robotoBold,
                                                                            fontSize:
                                                                                10),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ];
                                      },
                                      /*footer: (pw.Context context) {
                                            return pw.Container(
                                              width: double.infinity,
                                              height: 200,
                                              child: pw.Image(
                                                  pw.MemoryImage(imageBytes2)),
                                            );
                                          },*/
                                    ),
                                  );

                                  final bytes = await pdf.save();
                                  final blob =
                                      html.Blob([bytes], 'application/pdf');
                                  final url =
                                      html.Url.createObjectUrlFromBlob(blob);

                                  // Open the PDF in a new tab
                                  html.window.open(url, '_blank');

                                  // Optionally, revoke the object URL after some delay to free up resources
                                  Future.delayed(const Duration(seconds: 5),
                                      () {
                                    html.Url.revokeObjectUrl(url);
                                  });

                                  // Set isLoading to false to stop the loading indicator
                                  setState(() {
                                    isLoading = false;
                                  });
                                } catch (error) {
                                  // Handle the error, e.g., display an error message to the user
                                  print('Error: $error');
                                  // Set isLoading to false to stop the loading indicator
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                              }),
                        ),
                        canCreate
                            ? Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: MaterialButton(
                                    color: Colors.lightBlue,
                                    padding: EdgeInsets.all(15.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.add,
                                          color: Colors.white,
                                        ),
                                        Text(
                                          "Satır Ekle",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.white),
                                        ),
                                      ],
                                    ),
                                    onPressed: _showAddRowDialog),
                              )
                            : SizedBox.shrink(),
                        Container(
                          margin: EdgeInsets.all(8.0),
                          padding: EdgeInsets.only(left: 8.0),
                          width: MediaQuery.of(context).size.width * 0.2,
                          //decoration: BoxDecoration(color: Colors.grey),
                          child: TextFormField(
                            //controller: quantityController,
                            decoration: InputDecoration(
                                hintText: 'Ara...',
                                hintStyle:
                                    TextStyle(fontSize: 14, color: Colors.grey),
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.white,
                                suffixIcon: Icon(Icons.search)),
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1),
                  ),
                  child: Container(
                    color: Colors.white,
                    height: MediaQuery.of(context).size.height * 0.22,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First row - "Toplam Birim Fiyat"
                        Row(
                          children: [
                            Container(
                              alignment: Alignment.centerLeft,
                              width: 300,
                              padding: EdgeInsets.only(left: 20),
                              child: Text('Toplam Tutar(KDV Hariç)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= ${projectBasedInvoiceProvider.getAmountWithoutKDV()}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10), // Add space between rows
                        // Second row - "Toplam Miktar"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Container(
                              alignment: Alignment.centerLeft,
                              width: 300,
                              padding: EdgeInsets.only(left: 20),
                              child: Text('Toplam KDV Oranı',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= %${projectBasedInvoiceProvider.getKdvRat()}",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10), // Add space between rows
                        // Third row - "Toplam Tutar(KDV Dahil)"
                        Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.red,
                              width: 2.0,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Container(
                                alignment: Alignment.centerLeft,
                                width: 250,
                                //padding: EdgeInsets.only(left: 20),
                                child: Text('Toplam Tutar(KDV Dahil)',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                              ),
                              // Amount cell
                              Container(
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.only(right: 20),
                                child: Text(
                                  "= ${projectBasedInvoiceProvider.getAmountWithKDV()}₺",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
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
            SizedBox(
              height: 10,
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.all(10),
                width: double.infinity,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width,
                  ),
                  child: SingleChildScrollView(
                    child: DataTable(
                      columns:
                          _getDataColumnsForChunk(), // Get columns for the current chunk
                      rows: List.generate(
                        paginatedData.length,
                        (index) {
                          final data = paginatedData[index];
                          return DataRow(cells: [
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.invoiceNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.invoiceNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.projectName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.projectName}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.companyName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.companyName}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            /*DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.season}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.season}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 11),
                                    ))))),*/
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.date}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.date}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            /*DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.createdAt}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.createdAt}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 11),
                                        ))))),*/
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.taxNoOrTCNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.taxNoOrTCNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.amountWithoutKDV}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.amountWithoutKDV}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.kdvRat}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '%${data.kdvRat}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.amountWithKDV}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.amountWithKDV}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.methodOfPayment}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.methodOfPayment}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            data.state == "Ödendi"
                                ? DataCell(Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('${data.state}',
                                          style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 10)),
                                      Icon(
                                        Icons.check_box,
                                        color: Colors.green,
                                      )
                                    ],
                                  ))
                                : data.state == "Ödenmedi"
                                    ? DataCell(Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text('${data.state}',
                                              style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 10)),
                                          Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                          )
                                        ],
                                      ))
                                    : data.state == "Kısmen Ödendi"
                                        ? DataCell(Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text('${data.state}',
                                                  style: TextStyle(
                                                      color: Colors.orange,
                                                      fontSize: 10)),
                                              Icon(
                                                Icons.money_off_csred_outlined,
                                                color: Colors.orange,
                                              )
                                            ],
                                          ))
                                        : data.state == "Gecikmiş"
                                            ? DataCell(Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text('${data.state}',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.deepOrange,
                                                          fontSize: 10)),
                                                  Icon(
                                                    Icons.warning,
                                                    color: Colors.deepOrange,
                                                  )
                                                ],
                                              ))
                                            : data.state == "Beklemede"
                                                ? DataCell(Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text('${data.state}',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.amber,
                                                              fontSize: 10)),
                                                      Icon(
                                                        Icons.hourglass_empty,
                                                        color: Colors.amber,
                                                      )
                                                    ],
                                                  ))
                                                : data.state == "İade Edildi	"
                                                    ? DataCell(Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text('${data.state}',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .blueGrey,
                                                                  fontSize:
                                                                      10)),
                                                          Icon(
                                                            Icons.undo,
                                                            color:
                                                                Colors.blueGrey,
                                                          )
                                                        ],
                                                      ))
                                                    : DataCell(Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            '${data.state}',
                                                            style: TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontSize: 10),
                                                          ),
                                                          Icon(
                                                            Icons.block,
                                                            color: Colors.grey,
                                                          )
                                                        ],
                                                      )),
                            DataCell(
                              Center(
                                child: data.file != null &&
                                        data.file!.isNotEmpty
                                    ? InkWell(
                                        onTap: () {
                                          _openFile(data.file!);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              MaterialCommunityIcons.file_pdf,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            SizedBox(width: 3),
                                            //Icon(Icons.visibility_outlined, color: Colors.blue),
                                          ],
                                        ),
                                      )
                                    : Text("No file"),
                              ),
                            ),
                            DataCell(
                              Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.comment}',
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: 150),
                                  padding: EdgeInsets.all(6.0),
                                  child: Center(
                                    child: Text(
                                      '${data.comment}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              canEdit
                                  ? Center(
                                      child: IconButton(
                                        icon: Icon(FontAwesomeIcons.edit,
                                            color: Colors.blue, size: 20,),
                                        onPressed: () =>
                                            _showEditDialog(context, data),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                            DataCell(
                              canDelete
                                  ? Center(
                                      child: InkWell(
                                        onTap: () => _confirmDelete(
                                            context, data.invoiceNo!),
                                        child: Icon(CupertinoIcons.delete,
                                            color: Colors.red, size: 20,),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ]);
                        },
                      ), // Get rows for the current chunk
                      columnSpacing: 2.0,
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          color: Colors.black,
                          width: 1,
                        ),
                        verticalInside: BorderSide(
                          color: Colors.black,
                          width: 1,
                        ),
                      ),
                      dataRowHeight: 35, // Row height
                      showBottomBorder: true,
                      headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 10
                      ),
                      headingRowHeight: 35,
                      headingRowColor: MaterialStateProperty.resolveWith(
                          (states) => Colors.green),
                      dataRowColor: MaterialStateProperty.resolveWith(
                        (states) => Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed Total Row (using Container instead of DataTable)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Pagination controls
                if (filteredData.length > _rowsPerPage)
                  Container(
                    padding: EdgeInsets.all(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          color: Colors.white,
                          child: IconButton(
                            icon: Icon(Icons.arrow_back),
                            onPressed: _currentPage > 0
                                ? () {
                                    setState(() {
                                      _currentPage--;
                                    });
                                  }
                                : null,
                          ),
                        ),
                        SizedBox(width: 8.0),
                        Text(
                          'Page ${_currentPage + 1} of $totalPages',
                          style: TextStyle(color: Colors.white),
                        ),
                        SizedBox(width: 8.0),
                        Container(
                          color: Colors.white,
                          margin: EdgeInsets.only(right: 10),
                          child: IconButton(
                            icon: Icon(Icons.arrow_forward),
                            onPressed: _currentPage < totalPages - 1
                                ? () {
                                    setState(() {
                                      _currentPage++;
                                    });
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Function to get the columns
  List<DataColumn> _getDataColumnsMobile() {
    List<DataColumn> columns = [
      DataColumn(
        headingRowAlignment: MainAxisAlignment.start,
        label: Text('FATURA NO',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('PROJE ADI',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('FİRMA ÜNVANI', style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      /*DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DÖNEM', style: TextStyle(color: Colors.white, fontSize: 7)),
      ),*/
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('FATURA TARİHİ',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      /*DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('SAAT', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),*/
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('VERGİ No / TC KİMLİK NO',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('TUTAR (KDV HARİÇ)',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('KDV ORANI',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('TOPLAM TUTAR (KDV DAHİL)',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('ÖDEME ŞEKLİ',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('ÖDEME DURUM',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DOSYA', style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('AÇIKLAMA',
            style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DÜZENLE', style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('SİL', style: TextStyle(color: Colors.white, fontSize: 6)),
      ),
    ];

    return columns;
  }

  // Function to get the columns
  List<DataColumn> _getDataColumnsForChunk() {
    List<DataColumn> columns = [
      DataColumn(
        headingRowAlignment: MainAxisAlignment.start,
        label: Text('FATURA NO',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('PROJE ADI',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('FİRMA ÜNVANI', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      /*DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DÖNEM', style: TextStyle(color: Colors.white, fontSize: 7)),
      ),*/
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('FATURA TARİHİ',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      /*DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('SAAT', style: TextStyle(color: Colors.white, fontSize: 10)),
      ),*/
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('VERGİ No / TC KİMLİK NO',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('TUTAR\n(KDV HARİÇ)',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('KDV ORANI',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('TOPLAM TUTAR(KDV DAHİL)',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('ÖDEME ŞEKLİ',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('ÖDEME DURUM',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DOSYA', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('AÇIKLAMA',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('DÜZENLE',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('SİL', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
    ];

    return columns;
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

  Future<void> _openFile(String fileUrl) async {
    try {
      if (kIsWeb) {
        // For web applications
        html.window.open(fileUrl, '_blank');
      } else {
        // For desktop and mobile
        final uri = Uri.parse(fileUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(
            uri,
            mode: LaunchMode.externalApplication, // This is key for desktop
          );
        } else {
          throw 'Could not launch $fileUrl';
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening file: ${e.toString()}')),
      );
    }
  }

  List<pw.Widget> _buildPdfDataTableChunks(
      pw.Font ttf, List<ProjectBasedInvoice> data) {
    List<pw.Widget> tables = [];

    //for (List<String> columnChunk in columnChunks) {
    tables.add(
      pw.Container(
        margin: const pw.EdgeInsets.all(20),
        child: pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              children: _getFDPdfDataColumnsForChunk(ttf),
            ),
            ..._getPdfDataRowsForChunk(data, ttf),
          ],
        ),
      ),
    );
    //}

    return tables;
  }

  List<pw.Widget> _getFDPdfDataColumnsForChunk(pw.Font ttf) {
    List<String> columns = [
      'FATURA No',
      'PROJE ADI',
      'FİRMA ÜNVANI',
      'FATURA TARİHİ',
      //'SAAT',
      'VERGİ No / TC KİMLİK N0',
      'TUTAR (KDV HARİÇ)',
      'KDV ORANI',
      'TOPLAM TUTAR(KDV DAHİL)',
      'ÖDEME ŞEKLİ',
      'ÖDEME DURUMU',
      'AÇIKLAMA',
    ];

    return columns.map((columnName) {
      return pw.Container(
        padding: pw.EdgeInsets.all(6.0),
        child: pw.Text(
          textAlign: pw.TextAlign.center,
          columnName,
          style: pw.TextStyle(
              fontSize: 6.0, fontWeight: pw.FontWeight.bold, font: ttf),
        ),
      );
    }).toList();
  }

  List<pw.TableRow> _getPdfDataRowsForChunk(
      List<ProjectBasedInvoice> data, pw.Font font) {
    return data.map((rowData) {
      return pw.TableRow(
        children: [
          _buildPdfCell(rowData.invoiceNo ?? '', font: font),
          _buildPdfCell(rowData.projectName ?? '', font: font),
          _buildPdfCell(rowData.companyName ?? '', font: font),
          _buildPdfCell(rowData.date ?? '', font: font),
          //_buildPdfCell(rowData.createdAt ?? '', font: font),
          _buildPdfCell(rowData.taxNoOrTCNo ?? '', font: font),
          _buildPdfCell(rowData.amountWithoutKDV?.toString() ?? '', font: font),
          _buildPdfCell("%${rowData.kdvRat?.toString()}" ?? '', font: font),
          _buildPdfCell(rowData.amountWithKDV?.toString() ?? '', font: font),
          _buildPdfCell(rowData.methodOfPayment ?? '', font: font),
          _buildPdfCell(rowData.state ?? '', font: font),
          _buildPdfCell(rowData.comment ?? '', font: font),
        ],
      );
    }).toList();
  }

  pw.Widget _buildPdfCell(String text,
      {pw.Font? font, PdfColor color = PdfColors.black}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5.0),
      child: pw.Center(
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 8,
            color: color,
            font: font, // Use the provided font
            fontFallback: [font!], // Fallback to the same font
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, ProjectBasedInvoice invoice) {
    // Initialize dropdown values with invoice data
    String? _selectedDropdownPaymentMethod = invoice.methodOfPayment;
    String? _selectedDropdownState = invoice.state;
    String? _selectedDropdownKdvRat =
        invoice.kdvRat != null ? '%${invoice.kdvRat}' : null;

    final _formKey = GlobalKey<FormState>();
    TextEditingController invoiceNoController =
        TextEditingController(text: invoice.invoiceNo);
    TextEditingController projectNameController =
        TextEditingController(text: invoice.projectName);
    TextEditingController companyNameController =
        TextEditingController(text: invoice.companyName);
    TextEditingController dateController =
        TextEditingController(text: invoice.date);
    //TextEditingController timeController = TextEditingController(text: invoice.createdAt);
    TextEditingController taxNoOrTCNoController =
        TextEditingController(text: invoice.taxNoOrTCNo);
    TextEditingController amountWithoutKDVController =
        TextEditingController(text: invoice.amountWithoutKDV.toString());
    TextEditingController amountWithKDVController =
        TextEditingController(text: invoice.amountWithKDV.toString());
    TextEditingController commentController =
        TextEditingController(text: invoice.comment);

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    void calculateAmountWithKDV() {
      // Sadece KDV oranı seçilmişse hesaplama yap
      if (_selectedDropdownKdvRat != null &&
          _selectedDropdownKdvRat!.isNotEmpty) {
        num? amountWithoutKDV = num.tryParse(amountWithoutKDVController.text);
        num? kdvRat =
            num.tryParse(_selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');

        if (amountWithoutKDV != null && kdvRat != null) {
          num amountWithKDV = amountWithoutKDV * (1 + kdvRat / 100);
          amountWithKDVController.text = amountWithKDV.toStringAsFixed(2);
        } else {
          amountWithKDVController.text = '';
        }
      } else {
        amountWithKDVController.text = '';
      }
    }

    // Sadece amountWithoutKDVController için listener ekle
    amountWithoutKDVController.addListener(calculateAmountWithKDV);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Center(child: Text("Proje Bazlı Fatura Güncelle")),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.4,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Fatura No",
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
                        controller: invoiceNoController,
                        decoration: InputDecoration(
                          hintText: 'Fatura No giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen Fatura No giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Proje Adı",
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
                        controller: projectNameController,
                        decoration: InputDecoration(
                          hintText: 'Proje adı giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen proje adı giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Firma Ünvanı",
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
                        controller: companyNameController,
                        decoration: InputDecoration(
                          hintText: 'Firma Ünvanı giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen firma ünvanı giriniz';
                          }
                          return null;
                        }),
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
                  Container(
                    margin: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: dateController,
                      decoration: InputDecoration(
                        //labelText: 'Tarih (dd/MM/yyyy)',
                        hintText: 'Tarih giriniz...',
                        suffixIcon: Icon(Icons.calendar_month),
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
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
                            dateController.text = formattedDate;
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
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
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
                        Text("Vergi No/TC Kimlik No",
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
                        controller: taxNoOrTCNoController,
                        decoration: InputDecoration(
                          hintText: 'Vergi No/TC Kimlik No giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen vergi No/TC Kimlik No fiyat giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Tutar(KDV Hariç)",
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
                        controller: amountWithoutKDVController,
                        decoration: InputDecoration(
                          hintText: 'Tutar(KDV Hariç) giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen tutar(KDV Hariç) giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("KDV Oranı",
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
                    margin: const EdgeInsets.only(left: 8.0, right: 20.0),
                    decoration: BoxDecoration(color: Colors.white),
                    child: DropdownButtonFormField(
                      dropdownColor: Colors.white,
                      iconDisabledColor: Colors.black,
                      iconEnabledColor: Colors.black,
                      isDense: true,
                      isExpanded: true,
                      hint: Text("Seç"),
                      value: _selectedDropdownKdvRat,
                      items: const [
                        DropdownMenuItem(
                          value: "",
                          child: Text("Seç"),
                        ),
                        DropdownMenuItem(
                          value: "%18",
                          child: Text("%18"),
                        ),
                        DropdownMenuItem(
                          value: "%19",
                          child: Text("%19"),
                        ),
                        DropdownMenuItem(
                          value: "%20",
                          child: Text("%20"),
                        ),
                      ],
                      onChanged: (newValue) {
                        setState(() {
                          _selectedDropdownKdvRat = newValue!;
                        });
                        calculateAmountWithKDV();
                      },
                      validator: (value) => value == null || value.isEmpty
                          ? 'Lüften kdv oranı seçiniz'
                          : null,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Toplam Tutar(KDV Dahil)",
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
                        controller: amountWithKDVController,
                        decoration: InputDecoration(
                          hintText: 'Toplam tutar(KDV Dahil) giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen Toplam tutar(KDV Dahil) giriniz';
                          }
                          return null;
                        }),
                  ),

                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Ödeme Şekli",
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
                      value: _selectedDropdownPaymentMethod,
                      items: const [
                        DropdownMenuItem(
                          value: "",
                          child: Text("Seç"),
                        ),
                        DropdownMenuItem(
                          value: "Nakit",
                          child: Text("Nakit"),
                        ),
                        DropdownMenuItem(
                          value: "Kredi Kartı",
                          child: Text("Kredi Kartı"),
                        ),
                        DropdownMenuItem(
                          value: "Havale",
                          child: Text("Havale"),
                        ),
                        DropdownMenuItem(
                          value: "Çek",
                          child: Text("Çek"),
                        ),
                        DropdownMenuItem(
                          value: "Senet",
                          child: Text("Senet"),
                        ),
                        DropdownMenuItem(
                          value: "Banka Kartı",
                          child: Text("Banka Kartı"),
                        ),
                        DropdownMenuItem(
                          value: "Dijital Cüzdan",
                          child: Text("Dijital Cüzdan"),
                        ),
                        DropdownMenuItem(
                          value: "Post Çeki",
                          child: Text("Post Çeki"),
                        ),
                        DropdownMenuItem(
                          value: "Kripto Para",
                          child: Text("Kripto Para"),
                        ),
                        DropdownMenuItem(
                          value: "Takas",
                          child: Text("Takas"),
                        ),
                        DropdownMenuItem(
                          value: "ÖDEME YOK",
                          child: Text("ÖDEME YOK"),
                        ),
                      ],
                      onChanged: (newValue) {
                        setState(() {
                          _selectedDropdownPaymentMethod = newValue!;
                        });
                        //_formKey.currentState?.validate();
                      },
                      /*validator: (value) =>
                                  value == null || value.isEmpty
                                      ? 'Lüften çalışma türü seçiniz'
                                      : null,*/
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Ödeme Durumu",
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
                          value: "Ödendi",
                          child: Text("Ödendi"),
                        ),
                        DropdownMenuItem(
                          value: "Ödenmedi",
                          child: Text("Ödenmedi"),
                        ),
                        DropdownMenuItem(
                          value: "Kısmen Ödendi",
                          child: Text("Kısmen Ödendi"),
                        ),
                        DropdownMenuItem(
                          value: "Gecikmiş",
                          child: Text("Gecikmiş"),
                        ),
                        DropdownMenuItem(
                          value: "Beklemede",
                          child: Text("Beklemede"),
                        ),
                        DropdownMenuItem(
                          value: "İade Edildi",
                          child: Text("İade Edildi"),
                        ),
                        DropdownMenuItem(
                          value: "İptal Edildi",
                          child: Text("İptal Edildi"),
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

                  Container(
                    margin: EdgeInsets.only(left: 60.0),
                    child: Row(
                      children: [
                        Text("Dosya Ekle",
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold)),
                        Text("",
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
                  Container(
                    margin: EdgeInsets.all(8.0),
                    child: TextFormField(
                      maxLines: 3,
                      controller: commentController,
                      decoration: InputDecoration(
                        hintText: 'Açıklama giriniz...',
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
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
            child: Text("İptal"),
          ),
          TextButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                try {
                  String? fileUrl;

                  // Upload file if one was selected
                  if (_pickedFile != null) {
                    fileUrl = await _uploadFileToStorage();
                  }

                  // Convert text to numbers
                  num? amountWithoutKDV =
                      num.tryParse(amountWithoutKDVController.text);
                  num? kdvRat = num.tryParse(
                      _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                  num? amountWithKDV =
                      num.tryParse(amountWithKDVController.text);

                  final updatedData = {
                    'invoiceNo': invoiceNoController.text,
                    'projectName': projectNameController.text,
                    'companyName': companyNameController.text,
                    'date': dateController.text,
                    //'createdAt': timeController.text, // optional: add timestamp
                    'taxNoOrTCNo': taxNoOrTCNoController.text,
                    'amountWithoutKDV': amountWithoutKDV,
                    'kdvRat': kdvRat,
                    'amountWithKDV': amountWithKDV,
                    'methodOfPayment': _selectedDropdownPaymentMethod,
                    'state': _selectedDropdownState,
                    'file': fileUrl,
                    'comment': commentController.text,
                  };
                  // 3. DOĞRUDAN ActivityDB'ye UPDATE aktivitesi ekle
                  await FirebaseFirestore.instance
                      .collection("ActivityDB")
                      .add({
                    'id': invoiceNoController.text,
                    'type': 'update',
                    'title': 'Cordel Proje Bazlı Fatura Güncelledi',
                    'description':
                        '${invoiceNoController.text} numaralı proje bazlı fatura güncellendi. ',
                    'date': Timestamp.now(),
                    'user': Hive.box("userbox").get("name").toString(),
                    'color': 'yellow',
                  });
                  final provider = Provider.of<ProjectBasedInvoiceProvider>(
                      context,
                      listen: false);
                  await provider.updateprojectBasedInvoice(
                    invoiceNo: invoice.invoiceNo!,
                    updatedData: updatedData,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            "Cordel proje bazlı fatura başarılıyla güncellendi!")),
                  );
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text("Fatura güncellenirken hata oluştu: $e")),
                  );
                }
              }
            },
            child: Text("Kaydet"),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String invoiceNo) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        //title: Text("Confirm Delete"),
        content: Text("Bu faturayı silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("İptal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Sil", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final provider =
            Provider.of<ProjectBasedInvoiceProvider>(context, listen: false);
        await provider.deleteprojectBasedInvoice(invoiceNo);
        // 2. DOĞRUDAN ActivityDB'ye DELETE aktivitesi ekle
        await FirebaseFirestore.instance.collection("ActivityDB").add({
          'id': invoiceNo,
          'type': 'delete',
          'title': 'Cordel Proje Bazlı Fatura Sildi',
          'description': '$invoiceNo numaralı proje bazlı fatura silindi',
          'date': Timestamp.now(),
          'user': Hive.box("userbox").get("name").toString(),
          'color': 'red',
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Cordel proje bazlı fatura başarıyla silindi!")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  "Cordel proje bazlı fatura silerken bir hata oluştu: $e")),
        );
      }
    }
  }
}
