import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../data/simple-data.dart';

class InvoicPaymentDetailsWidget extends StatefulWidget {
  const InvoicPaymentDetailsWidget({super.key});

  @override
  State<InvoicPaymentDetailsWidget> createState() => _InvoicPaymentDetailsWidgetState();
}

class _InvoicPaymentDetailsWidgetState extends State<InvoicPaymentDetailsWidget> {
  // Change your state variables
  PlatformFile? _pickedFile;
  Uint8List? webFileBytes;
  late String _sortColumnName;
  late bool _sortAscending;
  List<String>? _filterTexts;
  bool _willSearch = true;
  Timer? _timer;
  int? _latestTick;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _sortColumnName = 'browser';
    _sortAscending = false;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_willSearch) {
        if (_latestTick != null && timer.tick > _latestTick!) {
          _willSearch = true;
        }
      }
      if (_willSearch) {
        _willSearch = false;
        _latestTick = null;
        setState(() {
          if (_filterTexts != null && _filterTexts!.isNotEmpty) {
            _filterTexts = _filterTexts;
            print('filterTexts = $_filterTexts');
          }
        });
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
    _timer = null;
  }

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    final projectNameController = TextEditingController();
    TextEditingController costumerNameController = TextEditingController();
    TextEditingController locationController = TextEditingController();
    TextEditingController stateController = TextEditingController();
    final startDateController = TextEditingController();
    final endDateController = TextEditingController();
    TextEditingController contactController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (context, StateSetter setState) {
              return AlertDialog(
                title: Center(child: Text('Proje Oluşur')),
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
                                hintText: 'Proje Adı giriniz...',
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
                              controller: costumerNameController,
                              decoration: InputDecoration(
                                hintText: 'Müşteri Adı giriniz...',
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
                              Text("Lokasyon",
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
                              controller: locationController,
                              decoration: InputDecoration(
                                hintText: 'Lokasyon değeri giriniz...',
                                hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Lütfen lokasyon giriniz';
                                }
                                return null;
                              }),
                        ),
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
                          margin: EdgeInsets.all(8.0),
                          child: TextFormField(
                              controller: stateController,
                              decoration: InputDecoration(
                                hintText: 'Proje durumu giriniz...',
                                hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Lütfen proje durumu giriniz';
                                }
                                return null;
                              }),
                        ),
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
                          margin: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: startDateController,
                            decoration: InputDecoration(
                              //labelText: 'TARİH (dd/MM/yyyy)',
                              hintText: 'Başlangıç Tarihi giriniz...',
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
                          margin: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: endDateController,
                            decoration: InputDecoration(
                              //labelText: 'TARİH (dd/MM/yyyy)',
                              hintText: 'Bitiş Tarihi giriniz...',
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
                                  endDateController.text = formattedDate;
                                });
                              }
                            },
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              Text("Sorumlu Kişi",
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
                              controller: costumerNameController,
                              decoration: InputDecoration(
                                hintText: 'Sorumlu kişi giriniz...',
                                hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Lütfen sorumlu kişi giriniz';
                                }
                                return null;
                              }),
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
                                color: _pickedFile == null ? Colors.black : Colors.transparent,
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
                          onTap: () async{
                            await _pickFile(); // pick işlemi async olduğu için beklenmeli
                            setState(() {});   // ana widget'ı rebuild etmek için
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    child: Text('Kaydet'),
                    onPressed: () {
                      Navigator.of(context).pop();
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
            }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Card(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          "Faturalar & Ödemeler",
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
                              "Görev Oluşur",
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
            Container(
              padding: const EdgeInsets.all(8.0),
              child: WebDataTable(
                header: Text(' '),
                actions: [
                  Container(
                    width: 300,
                    child: TextFormField(
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Ara...',
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFCCCCCC),
                          ),
                        ),
                        border: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFCCCCCC),
                          ),
                        ),
                      ),
                      onChanged: (text) {
                        _filterTexts = text.trim().split(' ');
                        _willSearch = false;
                        _latestTick = _timer?.tick;
                      },
                    ),
                  ),
                ],
                source: WebDataTableSource(
                  sortColumnName: _sortColumnName,
                  sortAscending: _sortAscending,
                  filterTexts: _filterTexts,
                  columns: [
                    WebDataColumn(
                      name: 'Fatura No',
                      label: const Text('Fatura No', style: TextStyle(fontWeight: FontWeight.bold),),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'Müşteri/Proje',
                      label: const Text('Müşteri/Proje', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'Tarih',
                      label: const Text('Tarih', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'Son Ödeme T.',
                      label: const Text('Son Ödeme T.', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'Tutar (₺)',
                      label: const Text('Tutar (₺)', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                      sortable: false,
                    ),
                    WebDataColumn(
                      name: 'Durum',
                      label: const Text('Durum	', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                      sortable: false,
                    ),
                    WebDataColumn(
                      name: 'Ödeme Yöntemi',
                      label: const Text('Ödeme Yöntemi', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                      sortable: false,
                    ),
                    WebDataColumn(
                      name: 'Düzenle',
                      label: const Text(
                        'Düzenle',
                        style:
                        TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            FontAwesomeIcons.edit,
                            size: 18,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            //_showUpdateDialog(context, value);
                          },
                        ),
                      ),
                    ),
                    WebDataColumn(
                      name: 'Sil',
                      label: const Text(
                        'Sil',
                        style:
                        TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            CupertinoIcons.delete,
                            color: Colors.red,
                            size: 18,
                          ),
                          onPressed: () async {},
                        ),
                      ),
                    ),
                  ],
                  rows: SampleData().data,
                  selectedRowKeys: _selectedRowKeys,
                  onTapRow: (rows, index) {
                    print('onTapRow(): index = $index, row = ${rows[index]}');
                  },
                  onSelectRows: (keys) {
                    print(
                        'onSelectRows(): count = ${keys.length} keys = $keys');
                    setState(() {
                      _selectedRowKeys = keys;
                    });
                  },
                  primaryKeyName: 'id',
                ),
                horizontalMargin: 100,
                onPageChanged: (offset) {
                  print('onPageChanged(): offset = $offset');
                },
                onSort: (columnName, ascending) {
                  print(
                      'onSort(): columnName = $columnName, ascending = $ascending');
                  setState(() {
                    _sortColumnName = columnName;
                    _sortAscending = ascending;
                  });
                },
                onRowsPerPageChanged: (rowsPerPage) {
                  print('onRowsPerPageChanged(): rowsPerPage = $rowsPerPage');
                  setState(() {
                    if (rowsPerPage != null) {
                      _rowsPerPage = rowsPerPage;
                    }
                  });
                },
                rowsPerPage: _rowsPerPage,
              ),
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
            "Dosya Yükle",  // Always show "Dosya Yükle" instead of filename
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
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx', 'xls', 'xlsx'],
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

}
