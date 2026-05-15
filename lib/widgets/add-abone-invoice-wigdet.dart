import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/abone-invoice.dart';
import '../providers/cordel-invoices-providers/cordel-abone-invoice-provider.dart';

class AddAboneInvoiceWidget extends StatefulWidget {
  const AddAboneInvoiceWidget({super.key});

  @override
  State<AddAboneInvoiceWidget> createState() => _AddAboneInvoiceWidgetState();
}

class _AddAboneInvoiceWidgetState extends State<AddAboneInvoiceWidget> {
  String? _selectedDropdownPaymentMethod;
  String? _selectedDropdownState;
  String? _selectedDropdownKdvRat;
  int _currentPage = 0;
  final int _rowsPerPage = 8;
  String _searchQuery = '';
  bool isLoading = false;
  List<AboneInvoice> data = [];

  TextEditingController invoiceNoController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController titleController = TextEditingController();
  TextEditingController serviceTypeNoController = TextEditingController();
  TextEditingController seasonController = TextEditingController();
  TextEditingController amountWithoutKDVController = TextEditingController();
  TextEditingController amountWithKDVController = TextEditingController();
  TextEditingController commentController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  TimeOfDay startTime = TimeOfDay.now();
  //TimeOfDay endTime = TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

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
  //amountWithoutKDVController.addListener(calculateAmountWithKDV);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
                    labelText: 'Fatura No giriniz...',
                    hintStyle:
                    TextStyle(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(),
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
              child: TextField(
                controller: dateController,
                decoration: InputDecoration(
                  labelText: 'Tarih (dd/MM/yyyy)',
                  hintText: 'Tarih giriniz...',
                  suffixIcon: Icon(Icons.calendar_month),
                  hintStyle:
                  TextStyle(fontSize: 14, color: Colors.grey),
                  border: OutlineInputBorder(),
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
            ),
            Container(
              margin: EdgeInsets.only(left: 8.0),
              child: Row(
                children: [
                  Text("Ünvan",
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
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Ünvan giriniz...',
                    hintStyle:
                    TextStyle(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Lütfen ünvan giriniz';
                    }
                    return null;
                  }),
            ),
            Container(
              margin: EdgeInsets.only(left: 8.0),
              child: Row(
                children: [
                  Text("Hizmet Türü",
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
                  controller: serviceTypeNoController,
                  decoration: InputDecoration(
                    labelText: 'Hizmet Türü giriniz...',
                    hintStyle:
                    TextStyle(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Lütfen hizmet türü giriniz';
                    }
                    return null;
                  }),
            ),
            Container(
              margin: EdgeInsets.only(left: 8.0),
              child: Row(
                children: [
                  Text("Abonelik Dönem",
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
                  controller: seasonController,
                  decoration: InputDecoration(
                    labelText: 'Dönem giriniz...',
                    hintStyle:
                    TextStyle(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Lütfen Dönem giriniz';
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
                    labelText: 'Tutar(KDV Hariç) giriniz...',
                    hintStyle:
                    TextStyle(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(),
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
                    ? 'Lüften çalışma türü seçiniz'
                    : null,
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 8.0),
              child: Row(
                children: [
                  Text("Fatura Tutarı(KDV Dahil)",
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
                    labelText: 'Fatura tutarı giriniz...',
                    hintStyle:
                    TextStyle(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Lütfen fatura tutarı giriniz';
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
              ),
            ),
            SizedBox(height: 40,),
            TextButton(
              child: Text('Kaydet'),
              onPressed: () async {
                // Validate required fields
                if (invoiceNoController.text.isEmpty ||
                    serviceTypeNoController.text.isEmpty ||
                    titleController.text.isEmpty ||
                    seasonController.text.isEmpty ||
                    dateController.text.isEmpty ||
                    timeController.text.isEmpty ||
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
                  // Get the provider
                  final aboneInvoiceProvider =
                  Provider.of<CordelAboneInvoiceProvider>(context,
                      listen: false);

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
                    'createdAt': timeController.text ?? '',
                    'title': titleController.text ?? '',
                    'serviceType': serviceTypeNoController.text ?? '',
                    'season': seasonController.text ?? '',
                    'amountWithoutKDV': amountWithoutKDV ?? '',
                    'kdvRat': kdvRat ?? '',
                    'amountWithKDV': amountWithKDV ?? '',
                    'methodOfPayment': _selectedDropdownPaymentMethod ?? '',
                    'state': _selectedDropdownState ?? '',
                    'comment': commentController.text ?? '',
                  };

                  // Add to Firestore through the provider
                  await aboneInvoiceProvider.addAboneInvoice(newInvoice);

                  // Close the dialog
                  Navigator.of(context).pop();

                  // Show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Abone faturası başarıyla eklendi')),
                  );
                  setState(() {
                    invoiceNoController.clear();
                    dateController.clear();
                    timeController.clear();
                    titleController.clear();
                    serviceTypeNoController.clear();
                    seasonController.clear();
                    _selectedDropdownPaymentMethod = null;
                    _selectedDropdownState = null;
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
          ],
        ),
      ),
    );
  }
}
