import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/return-invoice.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-return-invoice-provider.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:universal_html/html.dart' as html;
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show ByteData, Uint8List, rootBundle;
import 'package:http/http.dart' as http;

import '../../models/activity.dart';
import '../../providers/activity-provider.dart';
import '../../providers/authNotifier-provider.dart';

class CordelReturnInvoiceWidget extends StatefulWidget {
  const CordelReturnInvoiceWidget({super.key});

  @override
  State<CordelReturnInvoiceWidget> createState() =>
      _CordelReturnInvoiceWidgetState();
}

class _CordelReturnInvoiceWidgetState extends State<CordelReturnInvoiceWidget> {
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
  List<ReturnInvoice> data = [];

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController returnNoController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController productController = TextEditingController();
    TextEditingController unitPriceController = TextEditingController();
    TextEditingController quantityController = TextEditingController();
    TextEditingController amountWithKDVController = TextEditingController();
    TextEditingController returnCauseController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    void calculateAmountWithKDV() {
      // Sadece KDV oranı seçilmişse hesaplama yap
      if (_selectedDropdownKdvRat != null &&
          _selectedDropdownKdvRat!.isNotEmpty) {
        num? unitPrice = num.tryParse(unitPriceController.text);
        num? quantity = num.tryParse(quantityController.text);
        num? amountWithoutKDV =
            unitPrice != null && quantity != null ? unitPrice * quantity : null;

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
    unitPriceController.addListener(calculateAmountWithKDV);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('İade Faturası Ekle')),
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
                          Text("İade No",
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
                          controller: returnNoController,
                          decoration: InputDecoration(
                            hintText: 'İade No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen İade No giriniz';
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
                          //labelText: 'TARİH (dd/MM/yyyy)',
                          hintText: 'Başlangıç Tarihi giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          suffixIcon: Icon(Icons.calendar_month),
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
                          Text("Ürün",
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
                          controller: productController,
                          decoration: InputDecoration(
                            hintText: 'Ürün giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen ürün giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Birim Fiyat",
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
                            hintText: 'Birim Fiyat giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen birim fiyat giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Miktar",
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
                            hintText: 'Miktar giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen miktar giriniz';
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
                          Text("Toplam Tutar",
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
                            hintText: 'Toplam Tutar giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen toplam tutar giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("İade Şekli",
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
                          Text("İade Nedeni",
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
                        controller: returnCauseController,
                        decoration: InputDecoration(
                          hintText: 'İade nedeni yazınız...',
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
                  if (returnNoController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      //timeController.text.isEmpty ||
                      invoiceNoController.text.isEmpty ||
                      productController.text.isEmpty ||
                      unitPriceController.text.isEmpty ||
                      quantityController.text.isEmpty ||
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
                    // Get the provider
                    final returnInvoiceProvider =
                        Provider.of<CordelReturnInvoiceProvider>(context,
                            listen: false);
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    // Convert text to numbers
                    num? unitPrice = num.tryParse(unitPriceController.text);
                    num? quantity = num.tryParse(quantityController.text);
                    num? kdvRat = num.tryParse(
                        _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                    num? amountWithKDV =
                        num.tryParse(amountWithKDVController.text);

                    // Create a new invoice object
                    final newInvoice = {
                      'returnNo': returnNoController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text,
                      'invoiceNo': invoiceNoController.text ?? '',
                      'product': productController.text ?? '',
                      'unitPrice': unitPrice ?? '',
                      'quantity': quantity ?? '',
                      'kdvRat': kdvRat ?? '',
                      'amountWithKDV': amountWithKDV ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'returnCause': returnCauseController.text ??
                          '', // optional: add timestamp
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: returnNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel İade Faturası Oluşturdu',
                      description:
                          '${returnNoController.text} iade faturası eklendi' ??
                              '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await returnInvoiceProvider.addReturnInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Cordel iade faturası başarıyla eklendi')),
                    );
                    setState(() {
                      returnNoController.clear();
                      dateController.clear();
                      //timeController.clear();
                      invoiceNoController.clear();
                      productController.clear();
                      unitPriceController.clear();
                      quantityController.clear();
                      amountWithKDVController.clear();
                      _selectedDropdownPaymentMethod = null;
                      _selectedDropdownKdvRat = null;
                      returnCauseController.clear();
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
                    returnNoController.clear();
                    dateController.clear();
                    //timeController.clear();
                    invoiceNoController.clear();
                    productController.clear();
                    unitPriceController.clear();
                    quantityController.clear();
                    amountWithKDVController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownKdvRat = null;
                    returnCauseController.clear();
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
    TextEditingController returnNoController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController productController = TextEditingController();
    TextEditingController unitPriceController = TextEditingController();
    TextEditingController quantityController = TextEditingController();
    TextEditingController amountWithKDVController = TextEditingController();
    TextEditingController returnCauseController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    void calculateAmountWithKDV() {
      // Sadece KDV oranı seçilmişse hesaplama yap
      if (_selectedDropdownKdvRat != null &&
          _selectedDropdownKdvRat!.isNotEmpty) {
        num? unitPrice = num.tryParse(unitPriceController.text);
        num? quantity = num.tryParse(quantityController.text);
        num? amountWithoutKDV =
            unitPrice != null && quantity != null ? unitPrice * quantity : null;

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
    unitPriceController.addListener(calculateAmountWithKDV);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('İade Faturası Ekle')),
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
                          Text("İade No",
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
                          controller: returnNoController,
                          decoration: InputDecoration(
                            hintText: 'İade No giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen İade No giriniz';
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
                          //labelText: 'TARİH (dd/MM/yyyy)',
                          hintText: 'Başlangıç Tarihi giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          suffixIcon: Icon(Icons.calendar_month),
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
                          Text("Ürün",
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
                          controller: productController,
                          decoration: InputDecoration(
                            hintText: 'Ürün giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen ürün giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Birim Fiyat",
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
                            hintText: 'Birim Fiyat giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen birim fiyat giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Miktar",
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
                            hintText: 'Miktar giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen miktar giriniz';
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
                          Text("Toplam Tutar",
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
                            hintText: 'Toplam Tutar giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen toplam tutar giriniz';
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
                          Text("İade Nedeni",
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
                        controller: returnCauseController,
                        decoration: InputDecoration(
                          hintText: 'İade nedeni yazınız...',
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
                  if (returnNoController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      //timeController.text.isEmpty ||
                      invoiceNoController.text.isEmpty ||
                      productController.text.isEmpty ||
                      unitPriceController.text.isEmpty ||
                      quantityController.text.isEmpty ||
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
                    // Get the provider
                    final returnInvoiceProvider =
                        Provider.of<CordelReturnInvoiceProvider>(context,
                            listen: false);
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    // Convert text to numbers
                    num? unitPrice = num.tryParse(unitPriceController.text);
                    num? quantity = num.tryParse(quantityController.text);
                    num? kdvRat = num.tryParse(
                        _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                    num? amountWithKDV =
                        num.tryParse(amountWithKDVController.text);

                    // Create a new invoice object
                    final newInvoice = {
                      'returnNo': returnNoController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text,
                      'invoiceNo': invoiceNoController.text ?? '',
                      'product': productController.text ?? '',
                      'unitPrice': unitPrice ?? '',
                      'quantity': quantity ?? '',
                      'kdvRat': kdvRat ?? '',
                      'amountWithKDV': amountWithKDV ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'returnCause': returnCauseController.text ??
                          '', // optional: add timestamp
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: returnNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel İade Faturası Oluşturdu',
                      description:
                          '${returnNoController.text} iade faturası eklendi' ??
                              '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await returnInvoiceProvider.addReturnInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Cordel iade faturası başarıyla eklendi')),
                    );
                    setState(() {
                      returnNoController.clear();
                      dateController.clear();
                      //timeController.clear();
                      invoiceNoController.clear();
                      productController.clear();
                      unitPriceController.clear();
                      quantityController.clear();
                      amountWithKDVController.clear();
                      _selectedDropdownPaymentMethod = null;
                      _selectedDropdownKdvRat = null;
                      returnCauseController.clear();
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
                    returnNoController.clear();
                    dateController.clear();
                    //timeController.clear();
                    invoiceNoController.clear();
                    productController.clear();
                    unitPriceController.clear();
                    quantityController.clear();
                    amountWithKDVController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownKdvRat = null;
                    returnCauseController.clear();
                  });
                },
              ),
            ],
          );
        });
      },
    );
  }

  List<ReturnInvoice> _filterData(List<ReturnInvoice> data) {
    if (_searchQuery.isEmpty) {
      return data;
    }
    return data.where((invoice) {
      return invoice.returnNo!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.date!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          invoice.companyName!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.materialName!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.unitPrice!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.quantity!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.returnCause!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.kdvRat!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.amountWithKDV!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      // Add more fields as needed
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    CordelReturnInvoiceProvider returnInvoiceProvider = Provider.of(context);
    returnInvoiceProvider.getReturnInvoiceData();
    final authNotifier = Provider.of<AuthNotifier>(context);

    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      returnInvoiceProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = returnInvoiceProvider.canViewCordelReturnInvoice;
    final canCreate = returnInvoiceProvider.canCreateCordelReturnInvoice;
    final canEdit = returnInvoiceProvider.canEditCordelReturnInvoice;
    final canDelete = returnInvoiceProvider.canDeleteCordelReturnInvoice;

    // Filter the data
    final filteredData =
        _filterData(returnInvoiceProvider.getReturnInvoiceDataList);

    // Calculate pagination
    final totalPages = (filteredData.length / _rowsPerPage).ceil();
    final startIndex = _currentPage * _rowsPerPage;
    final endIndex = startIndex + _rowsPerPage;
    final paginatedData = filteredData.sublist(
      startIndex,
      endIndex > filteredData.length ? filteredData.length : endIndex,
    );
    return Responsive(
      mobile: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Text(
                  "Gelen İade Faturası",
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
                                    Icon(Icons.add, color: Colors.green),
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
            padding: EdgeInsets.only(left: 8.0),
            //width: MediaQuery.of(context).size.width * 0.4,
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
                                    fontWeight: FontWeight.bold, fontSize: 8)),
                          ),
                          SizedBox(width: 15.0),
                          // Amount cell
                          Container(
                            alignment: Alignment.topRight,
                            padding: EdgeInsets.only(right: 10, top: 15),
                            child: Text(
                              "= ${returnInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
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
                                    fontWeight: FontWeight.bold, fontSize: 8)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.topRight,
                            padding: EdgeInsets.only(right: 10),
                            child: Text(
                              "= ${returnInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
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
                                "= ${returnInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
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
                              message: '${data.returnNo}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.returnNo}',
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
                              message: '${data.materialName}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.materialName}',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 8),
                                  ))))),
                          DataCell(Tooltip(
                              padding: EdgeInsets.all(10),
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
                              padding: EdgeInsets.all(10),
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
                              padding: EdgeInsets.all(10),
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
                              padding: EdgeInsets.all(10),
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
                              padding: EdgeInsets.all(10),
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
                              message: '${data.returnCause}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.returnCause}',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 8),
                                  ))))),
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
                                          context, data.returnNo!),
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
                    columnSpacing: 5.0,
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
                    headingRowHeight: 25,
                    showBottomBorder: true,
                    headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 8),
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
      tablet: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    "Gelen İade Faturası",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
                                final returnInvoiceProvider =
                                    Provider.of<CordelReturnInvoiceProvider>(context,
                                        listen: false);
                                final filteredData = _filterData(
                                    returnInvoiceProvider
                                        .getReturnInvoiceDataList);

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
                                            "İADE FATURASI LİSTESİ",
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
                                                                  'Toplam Birim Fiyat',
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
                                                                "= ${returnInvoiceProvider.getUnitPrice()}",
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
                                                                "= %${returnInvoiceProvider.getKdvRat()}",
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
                                                                        'Toplam Tutar',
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
                                                                      "= ${returnInvoiceProvider.getAmountWithKDV()}",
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
                                    mainAxisAlignment: MainAxisAlignment.start,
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
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(right: 20),
                            child: Text(
                              "= ${returnInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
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
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(right: 20),
                            child: Text(
                              "= ${returnInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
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
                                "= ${returnInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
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
                              message: '${data.returnNo}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.returnNo}',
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
                              padding: EdgeInsets.all(20),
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
                              message: '${data.materialName}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.materialName}',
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
                              message: '${data.returnCause}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.returnCause}',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 10),
                                  ))))),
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
                                          context, data.returnNo!),
                                      child: Icon(CupertinoIcons.delete,
                                          color: Colors.red),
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
                    dataRowHeight: 35, // Row height
                    headingRowHeight: 35,
                    showBottomBorder: true,
                    headingTextStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
          SizedBox(
            height: 15,
          ),
          // Pagination controls
          if (filteredData.length > _rowsPerPage)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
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
      desktop: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    "Gelen İade Faturası",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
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
                                final robotoBold = pw.Font.ttf(robotoBoldData);

                                final pdf = pw.Document();
                                final ByteData imageData1 = await rootBundle
                                    .load('assets/codel_energy.png');
                                final Uint8List imageBytes1 =
                                    imageData1.buffer.asUint8List();

                                // Get the current filtered data
                                final returnInvoiceProvider =
                                    Provider.of<CordelReturnInvoiceProvider>(
                                        context,
                                        listen: false);
                                final filteredData = _filterData(
                                    returnInvoiceProvider
                                        .getReturnInvoiceDataList);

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
                                            "GELEN İADE FATURA LİSTESİ",
                                            textAlign: pw.TextAlign.center,
                                            style: pw.TextStyle(
                                                font: robotoBold,
                                                fontSize: 12.0,
                                                fontWeight: pw.FontWeight.bold),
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
                                                                      left: 10,
                                                                      top: 10),
                                                              child: pw.Text(
                                                                  'Ara Toplam ',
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
                                                                "= ${returnInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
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
                                                                "= ${returnInvoiceProvider.calculateTotals(filteredData)['ToplamKDV']?.toStringAsFixed(2)}₺",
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
                                                                        'Genel Toplam ',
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
                                                                      "= ${returnInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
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
                      ),
                      canCreate
                          ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: MaterialButton(
                                  color: Colors.lightBlue,
                                  padding: EdgeInsets.all(15.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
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
                            child: Text('Ara Toplam',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(right: 20),
                            child: Text(
                              "= ${returnInvoiceProvider.calculateTotals(filteredData)['araToplam']?.toStringAsFixed(2)}₺",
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
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(right: 20),
                            child: Text(
                              "= ${returnInvoiceProvider.calculateTotals(filteredData)['toplamKDV']?.toStringAsFixed(2)}₺",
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
                                "= ${returnInvoiceProvider.calculateTotals(filteredData)['genelToplam']?.toStringAsFixed(2)}₺",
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
                              message: '${data.returnNo}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.returnNo}',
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
                              padding: EdgeInsets.all(20),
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
                              message: '${data.materialName}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.materialName}',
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
                              message: '${data.returnCause}',
                              child: Container(
                                  constraints: BoxConstraints(maxWidth: 80),
                                  child: Center(
                                      child: Text(
                                    '${data.returnCause}',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(fontSize: 10),
                                  ))))),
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
                                          context, data.returnNo!),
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
                    ), // Get rows for the current chunk
                    columnSpacing: 5.0,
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
                    headingRowHeight: 35,
                    showBottomBorder: true,
                    headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 10),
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
    );
  }

  // Function to get the columns
  List<DataColumn> _getDataColumnsMobile() {
    List<DataColumn> columns = [
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('İADE NO', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('İADE TARİHİ',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('TEDARİKÇİ ADI',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('FATURA NO',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('İADE EDİLEN MALZEME',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('BİRİM / MİKTAR',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('Birim FİYAT',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('TOPLAM', style: TextStyle(color: Colors.white, fontSize: 10)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('KDV ORANI',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('KDV TUTAR',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('İADE NEDENİ',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DÜZENLE', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('SİL', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
    ];
    return columns;
  }

  // Function to get the columns
  List<DataColumn> _getDataColumnsForChunk() {
    List<DataColumn> columns = [
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('İADE NO', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('İADE TARİHİ',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('TEDARİKÇİ ADI',
            style: TextStyle(color: Colors.white, fontSize: 10)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('FATURA NO',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('İADE EDİLEN MALZEME',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('BİRİM / MİKTAR',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('BİRİM FİYAT',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('TOPLAM', style: TextStyle(color: Colors.white, fontSize: 10)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('KDV ORANI',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('KDV TUTAR',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('İADE NEDENİ',
            style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label:
            Text('DÜZENLE', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
      DataColumn(
        headingRowAlignment: MainAxisAlignment.center,
        label: Text('SİL', style: TextStyle(color: Colors.white, fontSize: 8)),
      ),
    ];
    return columns;
  }

  List<pw.Widget> _buildPdfDataTableChunks(
      pw.Font ttf, List<ReturnInvoice> data) {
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
      'İADE NO',
      'İADE TARİHİ',
      //'SAAT',
      'TEDARİKÇİ ADI',
      'FATURA NO',
      'İADE EDİLEN MALZEME',
      'BİRİM / MİKTAR',
      'BİRİM FİYAT',
      'KDV ORANI',
      'KDV TUTARI',
      'TOPLAM',
      'İADE NEDENİ',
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
      List<ReturnInvoice> data, pw.Font font) {
    return data.map((rowData) {
      return pw.TableRow(
        children: [
          _buildPdfCell(rowData.returnNo ?? '', font: font),
          _buildPdfCell(rowData.date ?? '', font: font),
          //_buildPdfCell(rowData.createdAt ?? '', font: font),
          _buildPdfCell(rowData.companyName ?? '', font: font),
          _buildPdfCell(rowData.invoiceNo ?? '', font: font),
          _buildPdfCell(rowData.materialName ?? '', font: font),
          _buildPdfCell(rowData.unitPrice?.toString() ?? '', font: font),
          _buildPdfCell("%${rowData.quantity?.toString()}" ?? '', font: font),
          _buildPdfCell(rowData.kdvRat?.toString() ?? '', font: font),
          _buildPdfCell(rowData.amountWithKDV.toString() ?? '', font: font),
          _buildPdfCell(rowData.returnCause ?? '', font: font),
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

  void _showEditDialog(BuildContext context, ReturnInvoice invoice) {
    // Initialize dropdown values with invoice data
    String? _selectedDropdownKdvRat =
        invoice.kdvRat != null ? '%${invoice.kdvRat}' : null;

    final _formKey = GlobalKey<FormState>();
    final TextEditingController _returnNoController =
        TextEditingController(text: invoice.returnNo);
    final TextEditingController _dateController =
        TextEditingController(text: invoice.date);
    // Add controllers for other fields...
    TextEditingController returnNoController =
        TextEditingController(text: invoice.returnNo);
    TextEditingController dateController =
        TextEditingController(text: invoice.date);
    //TextEditingController timeController = TextEditingController(text: invoice.createdAt);
    TextEditingController companyNameController =
        TextEditingController(text: invoice.companyName);
    TextEditingController invoiceNoController =
        TextEditingController(text: invoice.invoiceNo);
    TextEditingController productController =
        TextEditingController(text: invoice.materialName);
    TextEditingController unitPriceController =
        TextEditingController(text: invoice.unitPrice.toString());
    TextEditingController quantityController =
        TextEditingController(text: invoice.quantity.toString());
    TextEditingController amountWithKDVController =
        TextEditingController(text: invoice.amountWithKDV.toString());
    TextEditingController returnCauseController =
        TextEditingController(text: invoice.returnCause);
    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
        TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    void calculateAmountWithKDV() {
      // Sadece KDV oranı seçilmişse hesaplama yap
      if (_selectedDropdownKdvRat != null &&
          _selectedDropdownKdvRat!.isNotEmpty) {
        num? unitPrice = num.tryParse(unitPriceController.text);
        num? quantity = num.tryParse(quantityController.text);
        num? amountWithoutKDV =
            unitPrice != null && quantity != null ? unitPrice * quantity : null;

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
    unitPriceController.addListener(calculateAmountWithKDV);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Center(child: Text("Gelen İade Faturası Güncelle")),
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
                        Text("İade No",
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
                        controller: returnNoController,
                        decoration: InputDecoration(
                          hintText: 'İade No giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen İade No giriniz';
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
                        //labelText: 'TARİH (dd/MM/yyyy)',
                        hintText: 'Başlangıç Tarihi giriniz...',
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                        suffixIcon: Icon(Icons.calendar_month),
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
                        Text("Tedarikçi Adı",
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
                          hintText: 'Tedarikçi Adı giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen tedarikçi adı giriniz';
                          }
                          return null;
                        }),
                  ),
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
                        Text("İade Edilen Malzeme",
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
                        controller: productController,
                        decoration: InputDecoration(
                          hintText: 'İade Edilen Malzeme giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen iade edilen malzeme giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Miktar",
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
                        controller: quantityController,
                        decoration: InputDecoration(
                          hintText: 'Miktar giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen miktar giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Birim Fiyat",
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
                        controller: unitPriceController,
                        decoration: InputDecoration(
                          hintText: 'Birim Fiyat giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen birim fiyat giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Toplam ",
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
                          hintText: 'Toplam giriniz...',
                          hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen toplam giriniz';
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
                        Text("KDV Tutarı ",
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
                        Text("İade Nedeni",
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
                      controller: returnCauseController,
                      decoration: InputDecoration(
                        hintText: 'İade nedeni yazınız...',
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
                  // Convert text to numbers
                  num? unitPrice = num.tryParse(unitPriceController.text);
                  num? quantity = num.tryParse(quantityController.text);
                  num? kdvRat = num.tryParse(
                      _selectedDropdownKdvRat?.replaceAll('%', '') ?? '0');
                  num? amountWithKDV =
                      num.tryParse(amountWithKDVController.text);

                  final updatedData = {
                    'returnNo': returnNoController.text,
                    'date': dateController.text,
                    //'createdAt': timeController.text,
                    'invoiceNo': invoiceNoController.text,
                    'product': productController.text,
                    'unitPrice': unitPrice,
                    'quantity': quantity,
                    'kdvRat': kdvRat,
                    'amountWithKDV': amountWithKDV,
                    'methodOfPayment': _selectedDropdownPaymentMethod,
                    'returnCause': returnCauseController.text,
                  };
                  // 3. DOĞRUDAN ActivityDB'ye UPDATE aktivitesi ekle
                  await FirebaseFirestore.instance
                      .collection("ActivityDB")
                      .add({
                    'id': returnNoController.text,
                    'type': 'update',
                    'title': 'Cordel Kira Faturası Güncelledi',
                    'description':
                        '${returnNoController.text} numaralı Cordel kira faturası güncellendi. ',
                    'date': Timestamp.now(),
                    'user': Hive.box("userbox").get("name").toString(),
                    'color': 'yellow',
                  });
                  final provider = Provider.of<CordelReturnInvoiceProvider>(
                      context,
                      listen: false);
                  await provider.updateReturnInvoice(
                    returnNo: invoice.returnNo!,
                    updatedData: updatedData,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text("İade Faturase Başarılıyla Güncellendi!")),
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

  Future<void> _confirmDelete(BuildContext context, String returnNo) async {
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
            Provider.of<CordelReturnInvoiceProvider>(context, listen: false);
        await provider.deleteReturnInvoice(returnNo);
        // 2. DOĞRUDAN ActivityDB'ye DELETE aktivitesi ekle
        await FirebaseFirestore.instance.collection("ActivityDB").add({
          'id': returnNo,
          'type': 'delete',
          'title': 'Cordel İade Faturası Sildi',
          'description': '$returnNo numaralı iade faturası silindi',
          'date': Timestamp.now(),
          'user': Hive.box("userbox").get("name").toString(),
          'color': 'red',
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cordel iade faturası başarıyla silindi!")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("Cordel iade faturası silerken bir hata oluştu: $e")),
        );
      }
    }
  }
}
