import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/collection-invoice.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-collection-invoice-provider.dart';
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

class CordelCollectionInvoiceWidget extends StatefulWidget {
  const CordelCollectionInvoiceWidget({super.key});

  @override
  State<CordelCollectionInvoiceWidget> createState() =>
      _CordelCollectionInvoiceWidgetState();
}

class _CordelCollectionInvoiceWidgetState extends State<CordelCollectionInvoiceWidget> {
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
  List<CollectionInvoice> data = [];

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController collectionNoController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController customerNameController = TextEditingController();
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    TextEditingController remainingBalanceController = TextEditingController();
    TextEditingController persResponsibleOController = TextEditingController();
    TextEditingController commentController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
    TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Tahsilat Faturası Ekle')),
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
                          Text("Tahsilat No",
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
                          controller: collectionNoController,
                          decoration: InputDecoration(
                            hintText: 'Tahsilat No giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Tahsilat No giriniz';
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
                          border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          suffixIcon: Icon(Icons.calendar_month)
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
                          Text("Müşteri Adı",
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
                          controller: customerNameController,
                          decoration: InputDecoration(
                            hintText: 'Müşteri adı giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen müşteri adı giriniz';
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
                          Text("Tahsil Edilen Tutar",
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
                          controller: amountController,
                          decoration: InputDecoration(
                            hintText: 'Tahsil Edilen Tutar giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Tahsil Edilen Tutar giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Kalan Bakiye",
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
                          controller: remainingBalanceController,
                          decoration: InputDecoration(
                            hintText: 'Kalan Bakiye giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen kalan bakiye giriniz';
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
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Tahsilat Edilen Kişi",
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
                          controller: persResponsibleOController,
                          decoration: InputDecoration(
                            hintText: 'Tahsilat Edilen Kişi giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen tahsilat edilen kişi giriniz';
                            }
                            return null;
                          }),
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
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          }),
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
                  if (collectionNoController.text.isEmpty ||
                      customerNameController.text.isEmpty ||
                      amountController.text.isEmpty ||
                      invoiceNoController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      commentController.text.isEmpty ||
                      _selectedDropdownPaymentMethod!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                          Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    // Get the provider
                    final collectionInvoiceProvider =
                    Provider.of<CordelCollectionInvoiceProvider>(context,
                        listen: false);
                    ActivityProvider _activityProvider= Provider.of<ActivityProvider>(context,
                        listen: false);
                    // Create a new invoice object
                    final newInvoice = {
                      'collectionNo': collectionNoController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text, // optional: add timestamp
                      'customerName': customerNameController.text ?? '',
                      'invoiceNo': invoiceNoController.text ?? '',
                      'amount': num.tryParse(amountController.text) ?? '',
                      'remainingBalance': num.tryParse(remainingBalanceController.text) ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'state': _selectedDropdownState ?? '',
                      'persResponsible': persResponsibleOController.text ?? '',
                      'comment': commentController.text ?? '',
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: collectionNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel Tahsilat Faturası Oluşturdu',
                      description: '${collectionNoController.text} tahsilat taturası eklendi' ?? '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await collectionInvoiceProvider.addCollectionInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Cordel tahsilat faturası başarıyla eklendi')),
                    );
                    setState(() {
                      collectionNoController.clear();
                      dateController.clear();
                      //timeController.clear();
                      customerNameController.clear();
                      invoiceNoController.clear();
                      amountController.clear();
                      remainingBalanceController.clear();
                      _selectedDropdownPaymentMethod=null;
                      _selectedDropdownState=null;
                      _selectedDropdownKdvRat=null;
                      persResponsibleOController.clear();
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
                    collectionNoController.clear();
                    dateController.clear();
                    //timeController.clear();
                    customerNameController.clear();
                    invoiceNoController.clear();
                    amountController.clear();
                    remainingBalanceController.clear();
                    _selectedDropdownPaymentMethod=null;
                    _selectedDropdownState=null;
                    _selectedDropdownKdvRat=null;
                    persResponsibleOController.clear();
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
    TextEditingController collectionNoController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    //TextEditingController timeController = TextEditingController();
    TextEditingController customerNameController = TextEditingController();
    TextEditingController invoiceNoController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    TextEditingController remainingBalanceController = TextEditingController();
    TextEditingController persResponsibleOController = TextEditingController();
    TextEditingController commentController = TextEditingController();

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
    TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Tahsilat Faturası Ekle')),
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
                          Text("Tahsilat No",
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
                          controller: collectionNoController,
                          decoration: InputDecoration(
                            hintText: 'Tahsilat No giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Tahsilat No giriniz';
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
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                            suffixIcon: Icon(Icons.calendar_month)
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
                          Text("Müşteri Adı",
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
                          controller: customerNameController,
                          decoration: InputDecoration(
                            hintText: 'Müşteri adı giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen müşteri adı giriniz';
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
                          Text("Tahsil Edilen Tutar",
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
                          controller: amountController,
                          decoration: InputDecoration(
                            hintText: 'Tahsil Edilen Tutar giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen Tahsil Edilen Tutar giriniz';
                            }
                            return null;
                          }),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Kalan Bakiye",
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
                          controller: remainingBalanceController,
                          decoration: InputDecoration(
                            hintText: 'Kalan Bakiye giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen kalan bakiye giriniz';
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
                    Container(
                      margin: EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Text("Tahsilat Edilen Kişi",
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
                          controller: persResponsibleOController,
                          decoration: InputDecoration(
                            hintText: 'Tahsilat Edilen Kişi giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen tahsilat edilen kişi giriniz';
                            }
                            return null;
                          }),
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
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          }),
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
                  if (collectionNoController.text.isEmpty ||
                      customerNameController.text.isEmpty ||
                      amountController.text.isEmpty ||
                      invoiceNoController.text.isEmpty ||
                      dateController.text.isEmpty ||
                      commentController.text.isEmpty ||
                      _selectedDropdownPaymentMethod!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                          Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }

                  try {
                    // Get the provider
                    final collectionInvoiceProvider =
                    Provider.of<CordelCollectionInvoiceProvider>(context,
                        listen: false);
                    ActivityProvider _activityProvider= Provider.of<ActivityProvider>(context,
                        listen: false);
                    // Create a new invoice object
                    final newInvoice = {
                      'collectionNo': collectionNoController.text ?? '',
                      'date': dateController.text ?? '',
                      //'createdAt': timeController.text, // optional: add timestamp
                      'customerName': customerNameController.text ?? '',
                      'invoiceNo': invoiceNoController.text ?? '',
                      'amount': num.tryParse(amountController.text) ?? '',
                      'remainingBalance': num.tryParse(remainingBalanceController.text) ?? '',
                      'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                      'state': _selectedDropdownState ?? '',
                      'persResponsible': persResponsibleOController.text ?? '',
                      'comment': commentController.text ?? '',
                    };
                    // 2. AKTİVİTE OLUŞTUR ve EKLE
                    Activity activity = Activity(
                      id: collectionNoController.text ?? '',
                      type: 'create',
                      title: 'Yeni Cordel Tahsilat Faturası Oluşturdu',
                      description: '${collectionNoController.text} tahsilat taturası eklendi' ?? '',
                      date: DateTime.now(),
                      user: Hive.box("userbox").get("name").toString() ?? '',
                      color: 'green',
                    );
                    // Add to Firestore through the provider
                    await collectionInvoiceProvider.addCollectionInvoice(newInvoice);
                    await _activityProvider.addActivity(activity);
                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Cordel tahsilat faturası başarıyla eklendi')),
                    );
                    setState(() {
                      collectionNoController.clear();
                      dateController.clear();
                      //timeController.clear();
                      customerNameController.clear();
                      invoiceNoController.clear();
                      amountController.clear();
                      remainingBalanceController.clear();
                      _selectedDropdownPaymentMethod=null;
                      _selectedDropdownKdvRat=null;
                      _selectedDropdownState=null;
                      persResponsibleOController.clear();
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
                },
              ),
            ],
          );
        });
      },
    );
  }

  List<CollectionInvoice> _filterData(List<CollectionInvoice> data) {
    if (_searchQuery.isEmpty) {
      return data;
    }
    return data.where((invoice) {
      return invoice.collectionNo!
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          invoice.customerName!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.date!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          invoice.invoiceNo!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          invoice.methodOfPayment!.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          invoice.state!.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||

          invoice.persResponsible!
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      // Add more fields as needed
    }).toList();
  }


  @override
  Widget build(BuildContext context) {
    CordelCollectionInvoiceProvider collectionInvoiceProvider = Provider.of(context);
    collectionInvoiceProvider.getCollectionInvoiceData();
    final authNotifier = Provider.of<AuthNotifier>(context);
    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      collectionInvoiceProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = collectionInvoiceProvider.canViewCordelCollectionInvoice;
    final canCreate = collectionInvoiceProvider.canCreateCordelCollectionInvoice;
    final canEdit = collectionInvoiceProvider.canEditCordelCollectionInvoice;
    final canDelete = collectionInvoiceProvider.canDeleteCordelCollectionInvoice;

    // Filter the data
    final filteredData =
    _filterData(collectionInvoiceProvider.getCollectionInvoiceDataList);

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
                    "Tahsilat Faturası ",
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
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
                      canCreate? Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: InkWell(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(Icons.add, color: Colors.green, size: 12,),
                                Text("Satır Ekle",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Colors.green)),
                              ],
                            ),
                            onTap: _showAddRowDialogMobile),
                      ): SizedBox.shrink(),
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
                    hintStyle:
                    TextStyle(fontSize: 12, color: Colors.grey),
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
                    color: Colors.white,
                    //height: MediaQuery.of(context).size.height * 0.14,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First row - "Toplam Birim Fiyat"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Container(
                              alignment: Alignment.topLeft,
                              padding: EdgeInsets.only(left: 10, top: 15),
                              child: Text('Toplam Kalan Bakiye',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8)),
                            ),
                            // Amount cell
                            Container(
                              alignment: Alignment.topRight,
                              padding: EdgeInsets.only(right: 10, top: 15),
                              child: Text(
                                "= ${collectionInvoiceProvider.getRemainingBalance()}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                        // Third row - "Toplam Tutar(KDV Dahil)"
                        Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.all(10.0),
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
                                alignment: Alignment.topLeft,
                                //padding: EdgeInsets.only(left: 20),
                                child: Text('Toplam Tahsil Edilen Tutar',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 8)),
                              ),
                              // Amount cell
                              Container(
                                alignment: Alignment.topRight,
                                padding: EdgeInsets.only(right: 10),
                                child: Text(
                                  "= ${collectionInvoiceProvider.getAmount()}₺",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8),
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
            SizedBox(height: 10,),
            Expanded(
              child: Container(
                margin: EdgeInsets.only(left: 10, right: 10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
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
                                padding: EdgeInsets.all(10),
                                message: '${data.collectionNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.collectionNo}',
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
                                message: '${data.customerName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.customerName}',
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
                                message: '${data.amount}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.amount}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 8),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.remainingBalance}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.remainingBalance}',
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.state}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.state}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 10),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(10),
                                message: '${data.persResponsible}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.persResponsible}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 8),
                                        ))))),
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
                              canEdit?
                              Center(
                                child: IconButton(
                                  icon: Icon(FontAwesomeIcons.edit,
                                      color: Colors.blue, size: 15,),
                                  onPressed: () => _showEditDialog(context, data),
                                ),
                              ): SizedBox.shrink(),
                            ),
                            DataCell(
                              canDelete?
                              Center(
                                child: InkWell(
                                  onTap: () =>
                                      _confirmDelete(context, data.invoiceNo!),
                                  child: Icon(CupertinoIcons.delete,
                                      color: Colors.red, size: 15,),
                                ),
                              ): SizedBox.shrink(),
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
                      columnSpacing: 10,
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
                      "Tahsilat Faturası ",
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
                                  final collectionInvoiceProvider =
                                  Provider.of<CordelCollectionInvoiceProvider>(
                                      context,
                                      listen: false);
                                  final filteredData = _filterData(
                                      collectionInvoiceProvider
                                          .getCollectionInvoiceDataList);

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
                                              "TAHSİLAT FATURA LİSTESİ",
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
                                                                    'Toplam Kalan Bakiye',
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
                                                                  "= ${collectionInvoiceProvider.getRemainingBalance()}",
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
                                                                          'Toplam Tahsil Edilen Tutar',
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
                                                                        "= ${collectionInvoiceProvider.getAmount()}",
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
                        canCreate? Padding(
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
                        ): SizedBox.shrink(),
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
            Expanded(
              child: Container(
                margin: EdgeInsets.only(left: 10, right: 10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width * 0.9,),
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
                                message: '${data.collectionNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.collectionNo}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 11),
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
                                message: '${data.customerName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.customerName}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 11),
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
                                          style: TextStyle(fontSize: 11),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.amount}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.amount}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 11),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.remainingBalance}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.remainingBalance}',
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.state}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.state}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 10),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.persResponsible}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.persResponsible}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 11),
                                        ))))),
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
                              canEdit?
                              Center(
                                child: IconButton(
                                  icon: Icon(FontAwesomeIcons.edit,
                                      color: Colors.blue),
                                  onPressed: () => _showEditDialog(context, data),
                                ),
                              ): SizedBox.shrink(),
                            ),
                            DataCell(
                              canDelete?
                              Center(
                                child: InkWell(
                                  onTap: () =>
                                      _confirmDelete(context, data.invoiceNo!),
                                  child: Icon(CupertinoIcons.delete,
                                      color: Colors.red),
                                ),
                              ): SizedBox.shrink(),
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
                      columnSpacing: 20,
                      dataRowHeight: 40,
                      headingRowHeight: 40,
                      headingTextStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 12,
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
                          child: Text('Toplam Kalan Bakiye',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                        ),
                        // Amount cell
                        Container(
                          alignment: Alignment.topRight,
                          padding: EdgeInsets.only(right: 20),
                          child: Text(
                            "= ${collectionInvoiceProvider.getRemainingBalance()} TL",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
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
                            child: Text('Toplam Tahsil Edilen Tutar',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ),
                          // Amount cell
                          Container(
                            alignment: Alignment.topRight,
                            padding: EdgeInsets.only(right: 20),
                            child: Text(
                              "= ${collectionInvoiceProvider.getAmount()} TL",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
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
                      "Tahsilat Faturası ",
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
                                  final robotoBold = pw.Font.ttf(robotoBoldData);

                                  final pdf = pw.Document();
                                  final ByteData imageData1 = await rootBundle
                                      .load('assets/codel_energy.png');
                                  final Uint8List imageBytes1 =
                                  imageData1.buffer.asUint8List();

                                  // Get the current filtered data
                                  final collectionInvoiceProvider =
                                  Provider.of<CordelCollectionInvoiceProvider>(
                                      context,
                                      listen: false);
                                  final filteredData = _filterData(
                                      collectionInvoiceProvider
                                          .getCollectionInvoiceDataList);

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
                                              "TAHSİLAT FATURA LİSTESİ",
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
                                                                    'Toplam Kalan Bakiye',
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
                                                                  "= ${collectionInvoiceProvider.getRemainingBalance()}",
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
                                                                          'Toplam Tahsil Edilen Tutar',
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
                                                                        "= ${collectionInvoiceProvider.getAmount()}",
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
                        canCreate? Padding(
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
                                          fontSize: 14,
                                          color: Colors.white)),
                                ],
                              ),
                              onPressed: _showAddRowDialog),
                        ): SizedBox.shrink(),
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
                              width: 300, // Fixed width for alignment
                              padding: EdgeInsets.only(left: 20),
                              child: Text('Toplam Kalan Bakiye',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                            ),
                            SizedBox(width: 15.0),
                            // Amount cell
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(right: 20),
                              child: Text(
                                "= ${collectionInvoiceProvider.getRemainingBalance()}₺",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10), // Add space between rows
                        // Third row - "Toplam Tutar(KDV Dahil)"
                        Row(
                          children: [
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
                                children: [
                                  Container(
                                    alignment: Alignment.centerLeft,
                                    width: 250, // Fixed width for alignment
                                    //padding: EdgeInsets.only(left: 20),
                                    child: Text('Toplam Tahsil Edilen Tutar',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12)),
                                  ),
                                  SizedBox(width: 15.0),
                                  // Amount cell
                                  Container(
                                    alignment: Alignment.centerLeft,
                                    padding: EdgeInsets.only(right: 20),
                                    child: Text(
                                      "= ${collectionInvoiceProvider.getAmount()}₺",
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
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10,),
            Expanded(
              child: Container(
                margin: EdgeInsets.all(10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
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
                                message: '${data.collectionNo}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.collectionNo}',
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
                                message: '${data.customerName}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.customerName}',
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
                                message: '${data.amount}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.amount}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 10),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.remainingBalance}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.remainingBalance}',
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
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.state}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.state}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 10),
                                        ))))),
                            DataCell(Tooltip(
                                padding: EdgeInsets.all(20),
                                message: '${data.persResponsible}',
                                child: Container(
                                    constraints: BoxConstraints(maxWidth: 80),
                                    child: Center(
                                        child: Text(
                                          '${data.persResponsible}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 10),
                                        ))))),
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
                              canEdit?
                              Center(
                                child: IconButton(
                                  icon: Icon(FontAwesomeIcons.edit,
                                      color: Colors.blue, size: 20,),
                                  onPressed: () => _showEditDialog(context, data),
                                ),
                              ): SizedBox.shrink(),
                            ),
                            DataCell(
                              canDelete?
                              Center(
                                child: InkWell(
                                  onTap: () =>
                                      _confirmDelete(context, data.invoiceNo!),
                                  child: Icon(CupertinoIcons.delete,
                                      color: Colors.red, size: 20,),
                                ),
                              ): SizedBox.shrink(),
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
                      columnSpacing: 10,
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

  List<DataColumn> _getDataColumnsForMobile() {
    return [
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('TAHSİLAT No')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('TARİH')),
      /*DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('SAAT')),*/
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('MÜŞTERİ ADI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('FATURA NO')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('TAHSİL EDİLEN TUTARI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('KALAN BAKİYE')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('ÖDEME ŞEKLİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('ÖDEME DURUMU')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('TAHSİLATI YAPAN KİŞİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('AÇIKLAMA')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('DÜZENLE')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeaderMobile('SİL')),
    ];
  }

  List<DataColumn> _getDataColumnsForChunk() {
    return [
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('TAHSİLAT No')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('TARİH')),
      /*DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('SAAT')),*/
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('MÜŞTERİ ADI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('FATURA NO')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('TAHSİL EDİLEN TUTARI')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('KALAN BAKİYE')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('ÖDEME ŞEKLİ')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('ÖDEME DURUMU')),
      DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: _buildHeader('TAHSİLATI YAPAN KİŞİ')),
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
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: 8)),
    );
  }

  Widget _buildHeaderMobile(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: 6)),
    );
  }

  List<pw.Widget> _buildPdfDataTableChunks(
      pw.Font ttf, List<CollectionInvoice> data) {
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
      'TAHSİLAT No',
      'TARİHİ',
      //'SAAT',
      'MÜŞTERİ ADI',
      'FATURA No',
      'TAHSİL EDİLEN KİŞİ',
      'KALAN BAKİYE',
      'ÖDEME ŞEKLİ',
      'ÖDEME DURUMU',
      'TAHSİLATI YAPAN KİŞİ',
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
      List<CollectionInvoice> data, pw.Font font) {
    return data.map((rowData) {
      return pw.TableRow(
        children: [
          _buildPdfCell(rowData.collectionNo ?? '', font: font),
          _buildPdfCell(rowData.date ?? '', font: font),
          //_buildPdfCell(rowData.createdAt ?? '', font: font),
          _buildPdfCell(rowData.customerName ?? '', font: font),
          _buildPdfCell(rowData.invoiceNo ?? '', font: font),
          _buildPdfCell(rowData.amount.toString() ?? '', font: font),
          _buildPdfCell(rowData.remainingBalance.toString() ?? '', font: font),
          _buildPdfCell("%${rowData.methodOfPayment?.toString()}" ?? '', font: font),
          _buildPdfCell("%${rowData.state?.toString()}" ?? '', font: font),
          _buildPdfCell(rowData.persResponsible?.toString() ?? '', font: font),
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

  void _showEditDialog(BuildContext context, CollectionInvoice invoice) {
    // Initialize dropdown values with invoice data
    String? _selectedDropdownPaymentMethod = invoice.methodOfPayment;
    String? _selectedDropdownState = invoice.state;
    final _formKey = GlobalKey<FormState>();
    TextEditingController collectionNoController = TextEditingController(text: invoice.collectionNo);
    TextEditingController dateController = TextEditingController(text: invoice.date);
    //TextEditingController timeController = TextEditingController(text: invoice.createdAt);
    TextEditingController customerNameController = TextEditingController(text: invoice.customerName);
    TextEditingController invoiceNoController = TextEditingController(text: invoice.invoiceNo);
    TextEditingController amountController = TextEditingController(text: invoice.amount.toString());
    TextEditingController remainingBalanceController = TextEditingController(text: invoice.remainingBalance.toString());
    TextEditingController persResponsibleOController = TextEditingController(text: invoice.persResponsible);
    TextEditingController commentController = TextEditingController(text: invoice.comment);

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime =
    TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Center(child: Text("Tahsilat Faturası Güncelle")),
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
                        Text("Tahsilat No",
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
                        controller: collectionNoController,
                        decoration: InputDecoration(
                          hintText: 'Tahsilat No giriniz...',
                          hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen Tahsilat No giriniz';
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
                          hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: Icon(Icons.calendar_month)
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
                        Text("Müşteri Adı",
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
                          hintText: 'Müşteri adı giriniz...',
                          hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen müşteri adı giriniz';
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
                        Text("Tahsil Edilen Tutar",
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
                        controller: amountController,
                        decoration: InputDecoration(
                          hintText: 'Tahsil Edilen Tutar giriniz...',
                          hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen Tahsil Edilen Tutar giriniz';
                          }
                          return null;
                        }),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Kalan Bakiye",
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
                        controller: remainingBalanceController,
                        decoration: InputDecoration(
                          hintText: 'Kalan Bakiye giriniz...',
                          hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen kalan bakiye giriniz';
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
                  Container(
                    margin: EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: [
                        Text("Tahsilat Edilen Kişi",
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
                        controller: persResponsibleOController,
                        decoration: InputDecoration(
                          hintText: 'Tahsilat Edilen Kişi giriniz...',
                          hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen tahsilat edilen kişi giriniz';
                          }
                          return null;
                        }),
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
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Lütfen açıklama giriniz';
                          }
                          return null;
                        }),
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
                  final updatedData = {
                    'collectionNo': collectionNoController.text,
                    'date': dateController.text,
                    //'createdAt': timeController.text, // optional: add timestamp
                    'customerName': customerNameController.text,
                    'invoiceNo': invoiceNoController.text,
                    'amount': num.tryParse(amountController.text),
                    'remainingBalance': num.tryParse(remainingBalanceController.text),
                    'methodOfPayment': _selectedDropdownPaymentMethod,
                    'persResponsible': persResponsibleOController.text,
                    'comment': commentController.text,
                  };
                  // 3. DOĞRUDAN ActivityDB'ye UPDATE aktivitesi ekle
                  await FirebaseFirestore.instance
                      .collection("ActivityDB")
                      .add({
                    'id': collectionNoController.text,
                    'type': 'update',
                    'title': 'Cordel Tahsilat faturası Güncelledi',
                    'description': '${collectionNoController.text} numaralı tahsilat faturası güncellendi. ',
                    'date': Timestamp.now(),
                    'user': Hive.box("userbox").get("name").toString(),
                    'color': 'yellow',
                  });

                  final provider = Provider.of<CordelCollectionInvoiceProvider>(context,
                      listen: false);
                  await provider.updateCollectionInvoice(
                    collcetionNo: invoice.invoiceNo!,
                    updatedData: updatedData,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                        Text("Cordel tahsilat Faturası başarılıyla güncellendi!")),
                  );
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text("Cordel tahsilat faturası güncellenirken hata oluştu: $e")),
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
        Provider.of<CordelCollectionInvoiceProvider>(context, listen: false);
        await provider.deleteCollectionInvoice(invoiceNo);
        // 2. DOĞRUDAN ActivityDB'ye DELETE aktivitesi ekle
        await FirebaseFirestore.instance
            .collection("ActivityDB")
            .add({
          'id': invoiceNo,
          'type': 'delete',
          'title': 'Cordel Tahsilat Faturası Sildi',
          'description': '$invoiceNo numaralı tahsilat faturası silindi',
          'date': Timestamp.now(),
          'user': Hive.box("userbox").get("name").toString(),
          'color': 'red',
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cordel tahsilat faturası başarıyla silindi!")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cordel tahsilat faturası silerken bir hata oluştu: $e")),
        );
      }
    }
  }
}
