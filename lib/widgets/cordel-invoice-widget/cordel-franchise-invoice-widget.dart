import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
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
import 'package:universal_html/html.dart' as html;
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show ByteData, Uint8List, rootBundle;
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../models/activity.dart';
import '../../models/franchise-invoice.dart';
import '../../models/maintenance-service-invoice.dart';
import '../../providers/activity-provider.dart';
import '../../providers/authNotifier-provider.dart';
import '../../providers/cordel-invoices-providers/franchise-invoice-provider.dart';

class CordelFranchiseInvoiceWidget extends StatefulWidget {
  const CordelFranchiseInvoiceWidget({super.key});

  @override
  State<CordelFranchiseInvoiceWidget> createState() =>
      _CordelFranchiseInvoiceWidgetState();
}

class _CordelFranchiseInvoiceWidgetState
    extends State<CordelFranchiseInvoiceWidget> {
  String? _selectedDropdownPaymentMethod;
  String? _selectedDropdownFrnachiseType;
  String? _selectedDropdownFranchiseType;
  String? _selectedDropdownState;
  String? _selectedDropdownKdvRat;
  PlatformFile? _pickedFile;
  Uint8List? webFileBytes;
  String? _downloadURL;
  int _currentPage = 0;
  final int _rowsPerPage = 8;
  String _searchQuery = '';
  bool isLoading = false;
  List<MaintenanceServiceInvoice> data = [];

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController companyNameController = TextEditingController();
    TextEditingController policyNoController = TextEditingController();
    TextEditingController franchiseStartDateController =
        TextEditingController();
    TextEditingController franchiseEndDateController = TextEditingController();
    TextEditingController quantityController = TextEditingController();
    TextEditingController unitPriceController = TextEditingController();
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
            title: Center(child: Text('Sigorta Faturası Ekle')),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.5,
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
                          Text("Sigorta Şirketi",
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
                            hintText: 'Sigorta Şirketi giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen sigorta şirketi giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Poliçe No",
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
                          controller: policyNoController,
                          decoration: InputDecoration(
                            hintText: 'Poliçe No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen poliçe No giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sigorta Türü",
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
                        value: _selectedDropdownFranchiseType,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "Araç",
                            child: Text("proje"),
                          ),
                          DropdownMenuItem(
                            value: "ekipman",
                            child: Text("işçi"),
                          ),
                          DropdownMenuItem(
                            value: "genel sorumluluk",
                            child: Text("genel sorumluluk"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownFranchiseType = newValue!;
                          });
                          calculateAmountWithKDV();
                        },
                        validator: (value) => value == null || value.isEmpty
                            ? 'Lüften çalışma türü seçiniz'
                            : null,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sigorta Başlangıç Tarihi",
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
                        controller: franchiseStartDateController,
                        decoration: InputDecoration(
                          //labelText: 'Tarih (dd/MM/yyyy)',
                          hintText: 'Sigorta Başlangıç Tarihi giriniz...',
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
                              franchiseStartDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sigorta Bitiş Tarihi",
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
                        controller: franchiseEndDateController,
                        decoration: InputDecoration(
                          //labelText: 'Tarih (dd/MM/yyyy)',
                          hintText: 'Sigorta Bitiş Tarihi giriniz...',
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
                              franchiseEndDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Birim / Miktar",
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
                          controller: quantityController,
                          decoration: InputDecoration(
                            hintText: 'Birim / Miktar giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen birim / miktar giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Prim / Bedel",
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
                          controller: unitPriceController,
                          decoration: InputDecoration(
                            hintText: 'Prim / Bedel giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen prim / bedel giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Toplam",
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
                            hintText: 'Toplam giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Toplam giriniz';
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
                            ? 'Lüften çalışma türü seçiniz'
                            : null,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("KDV Tutarı",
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
                            hintText: 'KDV Tutarı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen KDV tutarı giriniz';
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
                      margin: const EdgeInsets.only(left: 8.0, right: 20.0),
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
                      margin: const EdgeInsets.only(left: 8.0, right: 20.0),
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
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.only(left: 8.0),
                            child: Row(
                              children: [
                                Text("Ek Dosya",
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
                          // File selection area
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _pickFile(setState);
                                },
                                child: Container(
                                  height: 100,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                      width: 2,
                                    ),
                                  ),
                                  child: _pickedFile == null
                                      ? Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.cloud_upload,
                                              size: 50,
                                              color: Colors.grey[400],
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              'Dosya Seçmek için Tıkla',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 10,
                                              ),
                                            ),
                                            /*SizedBox(height: 5),
                                            Text(
                                              '(JPG, PNG, PDF, DOC, XLS)',
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),*/
                                          ],
                                        )
                                      : _buildFilePreview(),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 16),

                          // Selected file info
                          if (_pickedFile != null)
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Seçilen Dosya:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue[800],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      _pickedFile!.name,
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    Text(
                                      'Boyut: ${(_pickedFile!.size / 1024).toStringAsFixed(2)} KB',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          SizedBox(height: 16),

                          // Download link (if uploaded successfully)
                          if (_downloadURL != null)
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dosya Başarıyla Yüklendi!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[800],
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () {
                                      // You can implement download functionality here
                                      //_showDownloadOptions();
                                    },
                                    child: Text(
                                      'İndirme Linki: ${_downloadURL!.substring(0, 50)}...',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        decoration: TextDecoration.underline,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Error message area
                          if (_pickedFile != null &&
                              _pickedFile!.size >
                                  10 * 1024 * 1024) // 10MB limit
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Dosya boyutu 10MB\'dan küçük olmalıdır',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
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
                    Container(
                      margin: EdgeInsets.all(8.0),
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
                      companyNameController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      //timeController.text.isEmpty ||
                      amountWithoutKDVController.text.isEmpty ||
                      _selectedDropdownPaymentMethod!.isEmpty ||
                      _selectedDropdownState!.isEmpty ||
                      _selectedDropdownKdvRat!.isEmpty ||
                      amountWithKDVController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    // Upload files first
                    String? imageFileUrl =
                        await _uploadFileToStorage(_pickedFile, 'imageFiles');
                    // Get the provider
                    final cordelFranchiseInvoiceProvider =
                        Provider.of<CordelFranchiseInvoiceProvider>(context,
                            listen: false);
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    // Convert text to numbers
                    num? amountWithoutKDV =
                        num.tryParse(amountWithoutKDVController.text);
                    num? kdvRat = num.tryParse(
                        _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                    num? amountWithKDV =
                        num.tryParse(amountWithKDVController.text);

                    // Create a new invoice object
                    final newInvoice = {
                      'invoiceNo': invoiceNoController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text,
                      'companyName': companyNameController.text ?? '',
                      'policyNo': policyNoController.text ?? '',
                      'frnachiseType': _selectedDropdownFrnachiseType ?? '',
                      'franchiseStartDate':
                          franchiseStartDateController.text ?? '',
                      'franchiseEndDate': franchiseEndDateController.text ?? '',
                      'quantity': quantityController.text ?? '',
                      'unitPrice': unitPriceController.text ?? '',
                      'kdvRat': kdvRat ?? '',
                      'amountWithoutKDV': amountWithoutKDV ?? '',
                      'amountWithKDV': amountWithKDV ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'state': _selectedDropdownState ?? '',
                      'imageFile': imageFileUrl ?? '',
                      'comment': commentController.text ?? '',
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: invoiceNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel Sigorta Faturesı Oluşturdu',
                      description:
                          '${invoiceNoController.text} numaralı Sigorta faturası eklendi' ??
                              '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await cordelFranchiseInvoiceProvider
                        .addFranchiseInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Cordel sigorta faturası başarıyla eklendi')),
                    );
                    setState(() {
                      invoiceNoController.clear();
                      dateController.clear();
                      //timeController.clear();
                      companyNameController.clear();
                      franchiseStartDateController.clear();
                      franchiseEndDateController.clear();
                      quantityController.clear();
                      unitPriceController.clear();
                      amountWithoutKDVController.clear();
                      amountWithKDVController.clear();
                      policyNoController.clear();
                      _selectedDropdownPaymentMethod = null;
                      _selectedDropdownState = null;
                      _selectedDropdownFrnachiseType = null;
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
                    dateController.clear();
                    //timeController.clear();
                    companyNameController.clear();
                    franchiseStartDateController.clear();
                    quantityController.clear();
                    unitPriceController.clear();
                    franchiseEndDateController.clear();
                    amountWithoutKDVController.clear();
                    amountWithKDVController.clear();
                    policyNoController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownState = null;
                    _selectedDropdownFrnachiseType = null;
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
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController companyNameController = TextEditingController();
    TextEditingController policyNoController = TextEditingController();
    TextEditingController franchiseStartDateController =
        TextEditingController();
    TextEditingController franchiseEndDateController = TextEditingController();
    TextEditingController quantityController = TextEditingController();
    TextEditingController unitPriceController = TextEditingController();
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
            title: Center(
                child: Text(
              'Sigorta Faturası Ekle',
              style: TextStyle(fontSize: 16),
            )),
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
                          Text("Sigorta Şirketi",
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
                            hintText: 'Sigorta Şirketi giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen sigorta şirketi giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Poliçe No",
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
                          controller: policyNoController,
                          decoration: InputDecoration(
                            hintText: 'Poliçe No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen poliçe No giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sigorta Türü",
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
                        value: _selectedDropdownFranchiseType,
                        items: const [
                          DropdownMenuItem(
                            value: "",
                            child: Text("Seç"),
                          ),
                          DropdownMenuItem(
                            value: "Araç",
                            child: Text("proje"),
                          ),
                          DropdownMenuItem(
                            value: "ekipman",
                            child: Text("işçi"),
                          ),
                          DropdownMenuItem(
                            value: "genel sorumluluk",
                            child: Text("genel sorumluluk"),
                          ),
                        ],
                        onChanged: (newValue) {
                          setState(() {
                            _selectedDropdownFranchiseType = newValue!;
                          });
                          calculateAmountWithKDV();
                        },
                        validator: (value) => value == null || value.isEmpty
                            ? 'Lüften çalışma türü seçiniz'
                            : null,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sigorta Başlangıç Tarihi",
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
                        controller: franchiseStartDateController,
                        decoration: InputDecoration(
                          //labelText: 'Tarih (dd/MM/yyyy)',
                          hintText: 'Sigorta Başlangıç Tarihi giriniz...',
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
                              franchiseStartDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Sigorta Bitiş Tarihi",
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
                        controller: franchiseEndDateController,
                        decoration: InputDecoration(
                          //labelText: 'Tarih (dd/MM/yyyy)',
                          hintText: 'Sigorta Bitiş Tarihi giriniz...',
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
                              franchiseEndDateController.text = formattedDate;
                            });
                          }
                        },
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Birim / Miktar",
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
                          controller: quantityController,
                          decoration: InputDecoration(
                            hintText: 'Birim / Miktar giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen birim / miktar giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Prim / Bedel",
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
                          controller: unitPriceController,
                          decoration: InputDecoration(
                            hintText: 'Prim / Bedel giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen prim / bedel giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Toplam",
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
                            hintText: 'Toplam giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Toplam giriniz';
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
                            ? 'Lüften çalışma türü seçiniz'
                            : null,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("KDV Tutarı",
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
                            hintText: 'KDV Tutarı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen KDV tutarı giriniz';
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
                      margin: const EdgeInsets.only(left: 8.0, right: 20.0),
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
                      margin: const EdgeInsets.only(left: 8.0, right: 20.0),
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
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.only(left: 8.0),
                            child: Row(
                              children: [
                                Text("Ek Dosya",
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
                          // File selection area
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _pickFile(setState);
                                },
                                child: Container(
                                  height: 100,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                      width: 2,
                                    ),
                                  ),
                                  child: _pickedFile == null
                                      ? Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.cloud_upload,
                                              size: 50,
                                              color: Colors.grey[400],
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              'Dosya Seçmek için Tıkla',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 10,
                                              ),
                                            ),
                                            /*SizedBox(height: 5),
                                            Text(
                                              '(JPG, PNG, PDF, DOC, XLS)',
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),*/
                                          ],
                                        )
                                      : _buildFilePreview(),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 16),

                          // Selected file info
                          if (_pickedFile != null)
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Seçilen Dosya:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue[800],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      _pickedFile!.name,
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    Text(
                                      'Boyut: ${(_pickedFile!.size / 1024).toStringAsFixed(2)} KB',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          SizedBox(height: 16),

                          // Download link (if uploaded successfully)
                          if (_downloadURL != null)
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dosya Başarıyla Yüklendi!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[800],
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () {
                                      // You can implement download functionality here
                                      //_showDownloadOptions();
                                    },
                                    child: Text(
                                      'İndirme Linki: ${_downloadURL!.substring(0, 50)}...',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        decoration: TextDecoration.underline,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Error message area
                          if (_pickedFile != null &&
                              _pickedFile!.size >
                                  10 * 1024 * 1024) // 10MB limit
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Dosya boyutu 10MB\'dan küçük olmalıdır',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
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
                    Container(
                      margin: EdgeInsets.all(8.0),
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
                      franchiseStartDateController.text.isEmpty ||
                      franchiseEndDateController.text.isEmpty ||
                      companyNameController.text.isEmpty ||
                      policyNoController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      unitPriceController.text.isEmpty ||
                      quantityController.text.isEmpty ||
                      //timeController.text.isEmpty ||
                      amountWithoutKDVController.text.isEmpty ||
                      _selectedDropdownPaymentMethod!.isEmpty ||
                      _selectedDropdownState!.isEmpty ||
                      _selectedDropdownKdvRat!.isEmpty ||
                      _selectedDropdownFrnachiseType!.isEmpty ||
                      amountWithKDVController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }
                  try {
                    // Upload files first
                    String? imageFileUrl =
                        await _uploadFileToStorage(_pickedFile, 'imageFiles');
                    // Get the provider
                    final cordelFranchiseInvoiceProvider =
                        Provider.of<CordelFranchiseInvoiceProvider>(context,
                            listen: false);
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    // Convert text to numbers
                    num? amountWithoutKDV =
                        num.tryParse(amountWithoutKDVController.text);
                    num? kdvRat = num.tryParse(
                        _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                    num? amountWithKDV =
                        num.tryParse(amountWithKDVController.text);

                    // Create a new invoice object
                    final newInvoice = {
                      'invoiceNo': invoiceNoController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text,
                      'companyName': companyNameController.text ?? '',
                      'policyNo': policyNoController.text ?? '',
                      'frnachiseType': _selectedDropdownFrnachiseType ?? '',
                      'franchiseStartDate':
                          franchiseStartDateController.text ?? '',
                      'franchiseEndDate': franchiseEndDateController.text ?? '',
                      'quantity': quantityController.text ?? '',
                      'unitPrice': unitPriceController.text ?? '',
                      'kdvRat': kdvRat ?? '',
                      'amountWithoutKDV': amountWithoutKDV ?? '',
                      'amountWithKDV': amountWithKDV ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'state': _selectedDropdownState ?? '',
                      'imageFile': imageFileUrl ?? '',
                      'comment': commentController.text ?? '',
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: invoiceNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel Sigorta Faturesı Oluşturdu',
                      description:
                          '${invoiceNoController.text} numaralı sigorta faturası eklendi' ??
                              '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await cordelFranchiseInvoiceProvider
                        .addFranchiseInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Cordel sigorta faturası başarıyla eklendi')),
                    );
                    setState(() {
                      invoiceNoController.clear();
                      dateController.clear();
                      //timeController.clear();
                      companyNameController.clear();
                      franchiseStartDateController.clear();
                      franchiseEndDateController.clear();
                      quantityController.clear();
                      unitPriceController.clear();
                      amountWithoutKDVController.clear();
                      amountWithKDVController.clear();
                      policyNoController.clear();
                      _selectedDropdownPaymentMethod = null;
                      _selectedDropdownState = null;
                      _selectedDropdownFrnachiseType = null;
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
                    dateController.clear();
                    //timeController.clear();
                    companyNameController.clear();
                    franchiseStartDateController.clear();
                    franchiseEndDateController.clear();
                    quantityController.clear();
                    unitPriceController.clear();
                    amountWithoutKDVController.clear();
                    amountWithKDVController.clear();
                    policyNoController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownState = null;
                    _selectedDropdownFrnachiseType = null;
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

  List<FranchiseInvoice> _filterData(List<FranchiseInvoice> data) {
    if (_searchQuery.isEmpty) {
      return data;
    }
    return data.where((invoice) {
      return invoice.invoiceNo!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.date!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          invoice.companyName!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.franchiseType!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.franchiseStartDate!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.franchiseEndDate!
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
    CordelFranchiseInvoiceProvider franchiseInvoiceProvider =
        Provider.of(context);
    franchiseInvoiceProvider.getFranchiseInvoiceData();

    final authNotifier = Provider.of<AuthNotifier>(context);

    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      franchiseInvoiceProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = franchiseInvoiceProvider.canViewCordelFranchiseInvoice;
    final canCreate = franchiseInvoiceProvider.canCreateCordelFranchiseInvoice;
    final canEdit = franchiseInvoiceProvider.canEditCordelFranchiseInvoice;
    final canDelete = franchiseInvoiceProvider.canDeleteCordelFranchiseInvoice;

    // Filter the data
    final filteredData =
        _filterData(franchiseInvoiceProvider.getFranchiseInvoiceDataList);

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
                    "Sigorta Faturası ",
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
                      Padding(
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
                      ),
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
                  suffixIcon: Icon(Icons.search),
                ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First row - "Toplam Birim Fiyat"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              alignment: Alignment.topLeft,
                              padding: EdgeInsets.only(left: 10, top: 15),
                              child: Text('Ara Toplam',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8)),
                            ),
                            SizedBox(width: 15.0),
                            // Amount cell
                            Container(
                              alignment: Alignment.topRight,
                              padding: EdgeInsets.only(right: 10, top: 15),
                              child: Text(
                                "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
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
                              child: Text('Toplam KDV(20%)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.topRight,
                              padding: EdgeInsets.only(right: 10),
                              child: Text(
                                "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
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
                                child: Text('Genel Toplam ',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 8)),
                              ),
                              SizedBox(width: 15.0),
                              // Amount cell
                              Container(
                                alignment: Alignment.topRight,
                                padding: EdgeInsets.only(right: 10),
                                child: Text(
                                  "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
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
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: _getDataColumnsForMobile(),
                      rows: List.generate(
                        paginatedData.length,
                        (index) {
                          final data = paginatedData[index];
                          return DataRow(cells: [
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(8),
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.policyNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.policyNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.franchiseType}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.franchiseType}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message:
                                    '${data.franchiseStartDate}-${data.franchiseEndDate}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.franchiseStartDate}-${data.franchiseEndDate}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.quantity}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.quantity}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.unitPrice}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.unitPrice}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '%${data.kdvRat}',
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
                                padding: EdgeInsets.all(20),
                                message:
                                    '${((data.quantity ?? 0) * (data.unitPrice ?? 0) * (data.kdvRat ?? 0) / 100).toStringAsFixed(2)}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${((data.quantity ?? 0) * (data.unitPrice ?? 0) * (data.kdvRat ?? 0) / 100).toStringAsFixed(2)}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message:
                                    '${((data.quantity ?? 0) * (data.unitPrice ?? 0))}₺',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${((data.quantity ?? 0) * (data.unitPrice ?? 0))}₺',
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
                                child: data.pdfFile != null &&
                                        data.pdfFile!.isNotEmpty
                                    ? InkWell(
                                        onTap: () {
                                          _openFile(data.pdfFile!);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              MaterialCommunityIcons.file_pdf,
                                              color: Colors.red,
                                              size: 25,
                                            ),
                                            SizedBox(width: 3),
                                            //Icon(Icons.visibility_outlined, color: Colors.blue),
                                          ],
                                        ),
                                      )
                                    : Text("Yüklenmedi",
                                        style: TextStyle(fontSize: 10)),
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
                      ),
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
                      columnSpacing: 10.0,
                      dataRowHeight: 30,
                      headingRowHeight: 25,
                      headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 8,
                      ),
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
            SizedBox(height: 10),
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
            SizedBox(height: 10),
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
                      "Sigorta Faturası ",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4.0),
                    margin: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.green,
                          width: 2.0,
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
                                  final projectBasedInvoiceProvider =
                                      Provider.of<CordelAboneInvoiceProvider>(context,
                                          listen: false);
                                  final filteredData = _filterData(
                                      projectBasedInvoiceProvider
                                          .getAboneInvoiceDataList);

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
                                              "ABONE FATURA LİSTESİ",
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
                                                                  "= ${aboneInvoiceProvider.getAmountWithoutKDV()}",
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
                                                                  "= %${aboneInvoiceProvider.getKDVRat()}",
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
                                                                        "= ${aboneInvoiceProvider.getTotalAmountWithKDV()}",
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
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: MaterialButton(
                              color: Colors.lightBlue,
                              padding: EdgeInsets.all(15.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(Icons.add, color: Colors.white),
                                  Text("Satır Ekle",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.white)),
                                ],
                              ),
                              onPressed: _showAddRowDialog),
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
                              child: Text('Ara Toplam',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15), // Add space between rows
                        // Second row - "Toplam Miktar"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Container(
                              alignment: Alignment.centerLeft,
                              width: 300,
                              padding: EdgeInsets.only(left: 20),
                              child: Text('Toplam KDV(%20)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8), // Add space between rows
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
                                child: Text('Genel Toplam',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Color(0xff800000))),
                              ),
                              // Amount cell
                              Container(
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.only(right: 20),
                                child: Text(
                                  "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xff800000)),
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
            Expanded(
              child: Container(
                margin: EdgeInsets.only(left: 10, right: 10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width * 0.9,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: _getDataColumnsForChunk(),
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.policyNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.policyNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.franchiseType}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.franchiseType}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message:
                                    '${data.franchiseStartDate}-${data.franchiseEndDate}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.franchiseStartDate}-${data.franchiseEndDate}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 8),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.quantity}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.quantity}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.unitPrice}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.unitPrice}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '%${data.kdvRat}',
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
                                message:
                                    '${((data.quantity ?? 0) * (data.unitPrice ?? 0) * (data.kdvRat ?? 0) / 100).toStringAsFixed(2)}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${((data.quantity ?? 0) * (data.unitPrice ?? 0) * (data.kdvRat ?? 0) / 100).toStringAsFixed(2)}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message:
                                    '${((data.quantity ?? 0) * (data.unitPrice ?? 0))}₺',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${((data.quantity ?? 0) * (data.unitPrice ?? 0))}₺',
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
                                child: data.pdfFile != null &&
                                        data.pdfFile!.isNotEmpty
                                    ? InkWell(
                                        onTap: () {
                                          _openFile(data.pdfFile!);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              MaterialCommunityIcons.file_pdf,
                                              color: Colors.red,
                                              size: 25,
                                            ),
                                            SizedBox(width: 3),
                                            //Icon(Icons.visibility_outlined, color: Colors.blue),
                                          ],
                                        ),
                                      )
                                    : Text("Yüklenmedi",
                                        style: TextStyle(fontSize: 10)),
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
                                        icon: Icon(
                                          FontAwesomeIcons.edit,
                                          color: Colors.blue,
                                          size: 20,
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
                                          size: 20,
                                        ),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ]);
                        },
                      ),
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
                      columnSpacing: 5.0,
                      dataRowHeight: 35,
                      headingRowHeight: 35,
                      headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 10,
                      ),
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
            SizedBox(height: 10),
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
                      "Sigorta Faturası ",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4.0),
                    margin: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.green,
                          width: 2.0,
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
                                  final robotoBold =
                                      pw.Font.ttf(robotoBoldData);

                                  final pdf = pw.Document();
                                  final ByteData imageData1 = await rootBundle
                                      .load('assets/codel_energy.png');
                                  final Uint8List imageBytes1 =
                                      imageData1.buffer.asUint8List();

                                  // Get the current filtered data
                                  final cordelFranchiseInvoiceProvider =
                                      Provider.of<
                                              CordelFranchiseInvoiceProvider>(
                                          context,
                                          listen: false);
                                  final filteredData = _filterData(
                                      cordelFranchiseInvoiceProvider
                                          .getFranchiseInvoiceDataList);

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
                                              "SİGORTA FATURA LİSTESİ",
                                              textAlign: pw.TextAlign.center,
                                              style: pw.TextStyle(
                                                  font: robotoBold,
                                                  fontSize: 12.0,
                                                  fontWeight:
                                                      pw.FontWeight.bold),
                                            ),
                                          ),
                                          ..._buildPdfDataTableChunks(
                                              robotoBold, filteredData),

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
                                                                    'Ara Toplam',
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
                                                                  "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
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
                                                                    'Toplam KDV(%20)',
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
                                                                  "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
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
                                                                          'Genel Toplam',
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
                                                                        "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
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
                        canView
                            ? Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: MaterialButton(
                                    color: Colors.lightBlue,
                                    padding: EdgeInsets.all(15.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Icon(Icons.add, color: Colors.white),
                                        Text("Satır Ekle",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors.white)),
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
                              child: Text('Ara Toplam',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15), // Add space between rows
                        // Second row - "Toplam Miktar"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Container(
                              alignment: Alignment.centerLeft,
                              width: 300,
                              padding: EdgeInsets.only(left: 20),
                              child: Text('Toplam KDV(%20)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8), // Add space between rows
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
                                child: Text('Genel Toplam',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Color(0xff800000))),
                              ),
                              // Amount cell
                              Container(
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.only(right: 20),
                                child: Text(
                                  "= ${franchiseInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xff800000)),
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
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width,
                  ),
                  child: SingleChildScrollView(
                    child: DataTable(
                      columns: _getDataColumnsForChunk(),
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.policyNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.policyNo}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.franchiseType}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.franchiseType}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message:
                                    '${data.franchiseStartDate} - ${data.franchiseEndDate}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.franchiseStartDate} - \n${data.franchiseEndDate}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.quantity}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.quantity}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.unitPrice}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${data.unitPrice}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '%${data.kdvRat}',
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
                                message:
                                    '${((data.quantity ?? 0) * (data.unitPrice ?? 0) * (data.kdvRat ?? 0) / 100).toStringAsFixed(2)}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${((data.quantity ?? 0) * (data.unitPrice ?? 0) * (data.kdvRat ?? 0) / 100).toStringAsFixed(2)}',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: TextStyle(fontSize: 10),
                                    ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message:
                                    '${((data.quantity ?? 0) * (data.unitPrice ?? 0))}₺',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                      '${((data.quantity ?? 0) * (data.unitPrice ?? 0))}₺',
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
                                              fontWeight: FontWeight.bold,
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
                                                  fontWeight: FontWeight.bold,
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
                                                      color: Colors.purple,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 10)),
                                              Icon(
                                                Icons.money_off_csred_outlined,
                                                color: Colors.purple,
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
                                                          fontWeight:
                                                              FontWeight.bold,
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
                                                                  Colors.orange,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 10)),
                                                      Icon(
                                                        Icons.hourglass_empty,
                                                        color: Colors.orange,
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
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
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
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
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
                                child: data.pdfFile != null &&
                                        data.pdfFile!.isNotEmpty
                                    ? InkWell(
                                        onTap: () {
                                          _openFile(data.pdfFile!);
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
                                    : Text("Yüklenmedi",
                                        style: TextStyle(fontSize: 10)),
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
                                        icon: Icon(
                                          FontAwesomeIcons.edit,
                                          color: Colors.blue,
                                          size: 20,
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
                                          size: 20,
                                        ),
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ]);
                        },
                      ),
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
                      columnSpacing: 5.0,
                      dataRowHeight: 35,
                      headingRowHeight: 35,
                      headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 10,
                      ),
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
                    padding: EdgeInsets.all(20),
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
  Future<void> _pickFile(StateSetter setState) async {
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

  Future<String?> _uploadFileToStorage(
      PlatformFile? file, String folder) async {
    if (file == null) return null;

    try {
      final storageRef = FirebaseStorage.instance.ref().child(
          '$folder/${DateTime.now().millisecondsSinceEpoch}_${file.name}');

      if (kIsWeb) {
        await storageRef.putData(webFileBytes!);
      } else {
        await storageRef.putFile(File(file.path!));
      }

      return await storageRef.getDownloadURL();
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

  List<DataColumn> _getDataColumnsForMobile() {
    return [
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('FATURA NO')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('TARİHİ')),
      /*DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('SAAT')),*/
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('SİGORTA \nŞİRKETİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('POLİÇE \nNO')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('SİGORTA \nTÜRÜ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('BAŞLANGIÇ - \nBİTİŞ TARİHİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('BİRİM / \nMİKTAR')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('SİGORTA \nTUTARI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('KDV \nORANI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('KDV \nTUTARI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('TOPLAM')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('ÖDEME \nŞEKLİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('ÖDEME \nDURUMU')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('EK DOSYA')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('AÇIKLAMA')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('DÜZENLE')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('SİL')),
    ];
  }

  List<DataColumn> _getDataColumnsForChunk() {
    return [
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('FATURA \nNO')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('TARİHİ')),
      /*DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobie('SAAT')),*/
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('SİGORTA \nŞİRKETİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('POLİÇE \nNO')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('SİGORTA \nTÜRÜ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('BAŞLANGIÇ -\nBİTİŞ TARİHİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('BİRİM / \nMİKTAR')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('PRİM / \nBEDEL')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('KDV \nORANI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('KDV \nTUTARI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('TOPLAM')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('ÖDEME \nŞEKLİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('ÖDEME \nDURUMU')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('EK DOSYA')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('AÇIKLAMA')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('DÜZENLE')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('SİL')),
    ];
  }

  Widget _buildHeader(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: 8)),
    );
  }

  Widget _buildHeaderMobie(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: 6)),
    );
  }

  List<pw.Widget> _buildPdfDataTableChunks(
      pw.Font ttf, List<FranchiseInvoice> data) {
    List<pw.Widget> tables = [];

    //for (List<String> columnChunk in columnChunks) {
    tables.add(
      pw.Container(
        margin: const pw.EdgeInsets.all(20),
        child: pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: pw.BoxDecoration(color: PdfColors.green),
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
      'FATURA \nNO',
      'TARİH',
      'SİGORTA \nŞİRKETİ',
      'POLİÇE \nNO',
      'SİGORTA \nTÜRÜ',
      'BAŞLANGIÇ - \nBİTİŞ TARİHİ',
      'BİRİM / \nMİKTAR',
      'PRİM / \nBEDEL',
      //'SAAT',
      'KDV \nORANI',
      'KDV \nTUTARI',
      'TOPLAM',
      'ÖDEME \nŞEKLİ',
      'ÖDEME \nDURUMU',
      'AÇIKLAMA',
    ];

    return columns.map((columnName) {
      return pw.Container(
        padding: pw.EdgeInsets.all(3.0),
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
      List<FranchiseInvoice> data, pw.Font font) {
    return data.map((rowData) {
      return pw.TableRow(
        children: [
          _buildPdfCell(rowData.invoiceNo ?? '', font: font),
          _buildPdfCell(rowData.date ?? '', font: font),
          //_buildPdfCell(rowData.createdAt ?? '', font: font),
          _buildPdfCell(rowData.companyName ?? '', font: font),
          _buildPdfCell(rowData.policyNo ?? '', font: font),
          _buildPdfCell(rowData.franchiseType ?? '', font: font),
          _buildPdfCell(
              "${rowData.franchiseStartDate ?? ''} - \n${rowData.franchiseEndDate ?? ''}",
              font: font),
          _buildPdfCell(rowData.quantity.toString() ?? '', font: font),
          _buildPdfCell(rowData.unitPrice.toString() ?? '', font: font),
          _buildPdfCell("%${rowData.kdvRat?.toString()}" ?? '', font: font),
          _buildPdfCell(rowData.amountKDV?.toString() ?? '', font: font),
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
            fontSize: 6,
            color: color,
            font: font, // Use the provided font
            fontFallback: [font!], // Fallback to the same font
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, FranchiseInvoice invoice) {
    // Initialize dropdown values with invoice data
    String? _selectedDropdownPaymentMethod = invoice.methodOfPayment;
    String? _selectedDropdownState = invoice.state;
    String? _selectedDropdownFranchiseType = invoice.franchiseType;
    String? _selectedDropdownKdvRat =
        invoice.kdvRat != null ? '%${invoice.kdvRat}' : null;

    final _formKey = GlobalKey<FormState>();
    TextEditingController invoiceNoController =
        TextEditingController(text: invoice.invoiceNo);
    TextEditingController dateController =
        TextEditingController(text: invoice.date);
    //TextEditingController timeController = TextEditingController(text: invoice.createdAt);
    TextEditingController companyNameController =
        TextEditingController(text: invoice.companyName);
    TextEditingController policyNoController =
        TextEditingController(text: invoice.policyNo);
    TextEditingController franchiseStartDateController =
        TextEditingController(text: invoice.franchiseStartDate);
    TextEditingController franchiseEndDateController =
        TextEditingController(text: invoice.franchiseEndDate);
    TextEditingController quantityDateController =
        TextEditingController(text: invoice.quantity.toString());
    TextEditingController unitPriceController =
        TextEditingController(text: invoice.unitPrice.toString());
    TextEditingController amountWithoutKDVController =
        TextEditingController(text: invoice.amountWithoutKDV.toString());
    TextEditingController amountWithKDVController =
        TextEditingController(text: invoice.amountWithKDV.toString());
    TextEditingController pdfFileController =
        TextEditingController(text: invoice.pdfFile);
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
        title: Center(child: Text("Sigorta Faturası Güncelle")),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.5,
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
                        Text("Sigorta Şirketi",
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
                          hintText: 'Sigorta Şirketi giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen sigorta şirketi giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Poliçe No",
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
                        controller: policyNoController,
                        decoration: InputDecoration(
                          hintText: 'Poliçe No giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen poliçe No giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Sigorta Türü",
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
                      value: _selectedDropdownFranchiseType,
                      items: const [
                        DropdownMenuItem(
                          value: "",
                          child: Text("Seç"),
                        ),
                        DropdownMenuItem(
                          value: "Araç",
                          child: Text("proje"),
                        ),
                        DropdownMenuItem(
                          value: "ekipman",
                          child: Text("işçi"),
                        ),
                        DropdownMenuItem(
                          value: "genel sorumluluk",
                          child: Text("genel sorumluluk"),
                        ),
                      ],
                      onChanged: (newValue) {
                        setState(() {
                          _selectedDropdownFranchiseType = newValue!;
                        });
                        calculateAmountWithKDV();
                      },
                      validator: (value) => value == null || value.isEmpty
                          ? 'Lüften çalışma türü seçiniz'
                          : null,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Sigorta Başlangıç Tarihi",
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
                      controller: franchiseStartDateController,
                      decoration: InputDecoration(
                        //labelText: 'Tarih (dd/MM/yyyy)',
                        hintText: 'Sigorta Başlangıç Tarihi giriniz...',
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
                            franchiseStartDateController.text = formattedDate;
                          });
                        }
                      },
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Sigorta Bitiş Tarihi",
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
                      controller: franchiseEndDateController,
                      decoration: InputDecoration(
                        //labelText: 'Tarih (dd/MM/yyyy)',
                        hintText: 'Sigorta Bitiş Tarihi giriniz...',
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
                            franchiseEndDateController.text = formattedDate;
                          });
                        }
                      },
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Birim / Miktar",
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
                        controller: quantityDateController,
                        decoration: InputDecoration(
                          hintText: 'Birim / Miktar giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen birim / miktar giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Prim / Bedel",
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
                        controller: unitPriceController,
                        decoration: InputDecoration(
                          hintText: 'Prim / Bedel giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen prim / bedel giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Toplam",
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
                          hintText: 'Toplam giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen Toplam giriniz';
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
                          ? 'Lüften çalışma türü seçiniz'
                          : null,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("KDV Tutarı",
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
                          hintText: 'KDV Tutarı giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen KDV tutarı giriniz';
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
                    margin: const EdgeInsets.only(left: 8.0, right: 20.0),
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
                    margin: const EdgeInsets.only(left: 8.0, right: 20.0),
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
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Ek Dosya",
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
                        // File selection area
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                _pickFile(setState);
                              },
                              child: Container(
                                height: 100,
                                width: 200,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 2,
                                  ),
                                ),
                                child: _pickedFile == null
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.cloud_upload,
                                            size: 50,
                                            color: Colors.grey[400],
                                          ),
                                          SizedBox(height: 10),
                                          Text(
                                            'Dosya Seçmek için Tıkla',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 10,
                                            ),
                                          ),
                                          /*SizedBox(height: 5),
                                            Text(
                                              '(JPG, PNG, PDF, DOC, XLS)',
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),*/
                                        ],
                                      )
                                    : _buildFilePreview(),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 16),

                        // Selected file info
                        if (_pickedFile != null)
                          Center(
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Seçilen Dosya:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[800],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    _pickedFile!.name,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  Text(
                                    'Boyut: ${(_pickedFile!.size / 1024).toStringAsFixed(2)} KB',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        SizedBox(height: 16),

                        // Download link (if uploaded successfully)
                        if (_downloadURL != null)
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dosya Başarıyla Yüklendi!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[800],
                                  ),
                                ),
                                SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () {
                                    // You can implement download functionality here
                                    //_showDownloadOptions();
                                  },
                                  child: Text(
                                    'İndirme Linki: ${_downloadURL!.substring(0, 50)}...',
                                    style: TextStyle(
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Error message area
                        if (_pickedFile != null &&
                            _pickedFile!.size > 10 * 1024 * 1024) // 10MB limit
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'Dosya boyutu 10MB\'dan küçük olmalıdır',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                      ],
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
                  // Upload files first
                  String? imageFileUrl =
                      await _uploadFileToStorage(_pickedFile, 'imageFiles');
                  // Convert text to numbers
                  num? amountWithoutKDV =
                      num.tryParse(amountWithoutKDVController.text);
                  num? kdvRat = num.tryParse(
                      _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                  num? amountWithKDV =
                      num.tryParse(amountWithKDVController.text);

                  final updatedData = {
                    'invoiceNo': invoiceNoController.text,
                    'date': dateController.text,
                    //'createdAt': timeController.text,
                    'companyName': companyNameController.text,
                    'policyNo': policyNoController.text,
                    'FrnachiseType': _selectedDropdownFrnachiseType,
                    'franchiseStartDate': franchiseStartDateController.text,
                    'franchiseEndDate': franchiseEndDateController.text,
                    'quantity': quantityDateController,
                    'unitPrice': unitPriceController,
                    'kdvRat': kdvRat,
                    'amountWithoutKDV': amountWithoutKDV,
                    'amountWithKDV': amountWithKDV,
                    'methodOfPayment': _selectedDropdownPaymentMethod,
                    'state': _selectedDropdownState,
                    'imageFile': imageFileUrl,
                    'comment': commentController.text,
                  };
                  // 3. DOĞRUDAN ActivityDB'ye UPDATE aktivitesi ekle
                  await FirebaseFirestore.instance
                      .collection("ActivityDB")
                      .add({
                    'id': invoiceNoController.text,
                    'type': 'update',
                    'title': 'Cordel Sigorta Faturası Güncelledi',
                    'description':
                        '${invoiceNoController.text} numaralı Sigorta faturası güncellendi. ',
                    'date': Timestamp.now(),
                    'user': Hive.box("userbox").get("name").toString(),
                    'color': 'yellow',
                  });
                  final provider = Provider.of<CordelFranchiseInvoiceProvider>(
                      context,
                      listen: false);
                  await provider.updateFranchiseInvoice(
                    returnNo: invoice.invoiceNo!,
                    updatedData: updatedData,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            "Cordel Sigorta faturası başarılıyla güncellendi!")),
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
            Provider.of<CordelFranchiseInvoiceProvider>(context, listen: false);
        await provider.deleteFranchiseInvoice(invoiceNo);
        // 2. DOĞRUDAN ActivityDB'ye DELETE aktivitesi ekle
        await FirebaseFirestore.instance.collection("ActivityDB").add({
          'id': invoiceNo,
          'type': 'delete',
          'title': 'Cordel Sigorta Faturası Sildi',
          'description': '$invoiceNo numaralı sigorta faturası silindi',
          'date': Timestamp.now(),
          'user': Hive.box("userbox").get("name").toString(),
          'color': 'red',
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cordel sigorta faturası başarıyla silindi!")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("Cordel sigorta faturası silerken bir hata oluştu: $e")),
        );
      }
    }
  }
}
