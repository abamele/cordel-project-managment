import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../providers/mainscreen-change-notifier.dart';
import '../../providers/wulhd-invoices-providers/wulhd-outgoing-invoice-provider.dart';

class WulhdOutgoingInvoice extends StatefulWidget {
  const WulhdOutgoingInvoice({super.key});

  @override
  State<WulhdOutgoingInvoice> createState() =>
      _WulhdOutgoingInvoiceState();
}

class _WulhdOutgoingInvoiceState
    extends State<WulhdOutgoingInvoice> {
  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController categoryNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Wulhd Giden Kategori Faturası Ekle')),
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
                          Text("Kategori Fatura Adı",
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
                          controller: categoryNameController,
                          decoration: InputDecoration(
                            hintText: 'Kategori fatura adı giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen kategori fatura adı giriniz';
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
                  if (categoryNameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                          Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }
                  try {
                    final _uuid = const Uuid().v4();
                    // Get the provider
                    final wulhdOutgoingInvoiceProvider =
                    Provider.of<WulhdOutgoingInvoiceProvider>(
                        context,
                        listen: false);

                    // Create a new invoice object
                    final newInvoice = {
                      'id': _uuid ?? '',
                      'categoryName': capitalizeEachWord(categoryNameController.text.trim()),
                    };

                    // Add to Firestore through the provider
                    await wulhdOutgoingInvoiceProvider
                        .addWulhdOutgoingInvoice(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Fatura başarıyla eklendi')),
                    );
                    setState(() {
                      categoryNameController.clear();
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
    TextEditingController categoryNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Wulhd Giden Kategori Faturası Ekle', style: TextStyle(fontSize: 16),)),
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
                          Text("Kategori Fatura Adı",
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
                          controller: categoryNameController,
                          decoration: InputDecoration(
                            hintText: 'Kategori fatura adı giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen kategori fatura adı giriniz';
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
                  if (categoryNameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                          Text('Lütfen tüm zorunlu alanları doldurunuz')),
                    );
                    return;
                  }
                  try {
                    final _uuid = const Uuid().v4();
                    // Get the provider
                    final wulhdOutgoingInvoiceProvider =
                    Provider.of<WulhdOutgoingInvoiceProvider>(
                        context,
                        listen: false);

                    // Create a new invoice object
                    final newInvoice = {
                      'id': _uuid ?? '',
                      'categoryName': capitalizeEachWord(categoryNameController.text.trim()),
                    };

                    // Add to Firestore through the provider
                    await wulhdOutgoingInvoiceProvider
                        .addWulhdOutgoingInvoice(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Fatura başarıyla eklendi')),
                    );
                    setState(() {
                      categoryNameController.clear();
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

  String capitalizeEachWord(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    WulhdOutgoingInvoiceProvider
    wulhdOutgoingInvoiceProvider = Provider.of(context);
    wulhdOutgoingInvoiceProvider
        .getWulhdOutgoingInvoiceData();

    return Responsive(
      mobile: Container(
        width: double.infinity,
        margin: EdgeInsets.all(10),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "WULHD GİDEN FATURA YÖNETİMİ",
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
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: InkWell(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(Icons.add, color: Colors.green, size: 12,),
                                  Text("Fatura Ekle",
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
            ),
            Expanded(
              // Changed from SizedBox to Expanded
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of items per row
                  crossAxisSpacing: 1, // Horizontal spacing between items
                  mainAxisSpacing: 1, // Vertical spacing between items
                  //childAspectRatio: 1.4, // Width/height ratio for each item
                ),
                itemCount: wulhdOutgoingInvoiceProvider
                    .getWulhdOutgoingDataList.length,
                itemBuilder: (context, index) {
                  final data = wulhdOutgoingInvoiceProvider
                      .getWulhdOutgoingDataList[index];
                  return InkWell(
                    child: Card(
                      margin: EdgeInsets.all(10),
                      color: Color(0xff800000),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FontAwesomeIcons.add,
                            size: 20,
                            color: Colors.white,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "${data.categoryName}",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 15),
                        ],
                      ),
                    ),
                    onTap: () {
                      if (data.categoryName == "Proforma Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelProformaInvoice);
                      } else if (data.categoryName == "Proje Bazlı Fatura") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelProjectBasedInvoice);
                      } else if (data.categoryName ==
                          "Standart Satış Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelStandartSalesInvoice);
                      } else if (data.categoryName == "Tahsilat Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelCollectionInvoice);
                      } else if (data.categoryName == "İade Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelReturnInvoice);
                      }
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
      tablet: Container(
        width: double.infinity,
        margin: EdgeInsets.all(10),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Card(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          "WULHD GİDEN FATURA ÖDEME YÖNETİMİ",
                          style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      InkWell(
                        child: Container(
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
                                    fontSize: 16,
                                    color: Colors.green),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Fatura Ekle ",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                        onTap: _showAddRowDialog,
                      ),
                    ],
                  )),
            ),
            Expanded(
              // Changed from SizedBox to Expanded
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // Number of items per row
                  crossAxisSpacing: 1, // Horizontal spacing between items
                  mainAxisSpacing: 1, // Vertical spacing between items
                  //childAspectRatio: 1.4, // Width/height ratio for each item
                ),
                itemCount: wulhdOutgoingInvoiceProvider
                    .getWulhdOutgoingDataList.length,
                itemBuilder: (context, index) {
                  final data = wulhdOutgoingInvoiceProvider
                      .getWulhdOutgoingDataList[index];
                  return InkWell(
                    child: Card(
                      margin: EdgeInsets.all(10),
                      color: Color(0xff800000),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FontAwesomeIcons.add,
                            size: 25,
                            color: Colors.white,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "${data.categoryName}",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 15),
                        ],
                      ),
                    ),
                    onTap: () {
                      if (data.categoryName == "Proforma Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelProformaInvoice);
                      } else if (data.categoryName == "Proje Bazlı Fatura") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelProjectBasedInvoice);
                      } else if (data.categoryName ==
                          "Standart Satış Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelStandartSalesInvoice);
                      } else if (data.categoryName == "Tahsilat Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelCollectionInvoice);
                      } else if (data.categoryName == "İade Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.cordelReturnInvoice);
                      }
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
      desktop: Container(
        width: double.infinity,
        margin: EdgeInsets.all(10),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Card(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          "WULHD GİDEN FATURA YÖNETİMİ",
                          style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                        ),
                      ),
                      InkWell(
                        child: Container(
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
                                "Fatura Ekle ",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                        onTap: _showAddRowDialog,
                      ),
                    ],
                  )),
            ),
            Expanded(
              // Changed from SizedBox to Expanded
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4, // Number of items per row
                  crossAxisSpacing: 10, // Horizontal spacing between items
                  mainAxisSpacing: 10, // Vertical spacing between items
                  childAspectRatio: 1.4, // Width/height ratio for each item
                ),
                itemCount: wulhdOutgoingInvoiceProvider
                    .getWulhdOutgoingDataList.length,
                itemBuilder: (context, index) {
                  final data = wulhdOutgoingInvoiceProvider
                      .getWulhdOutgoingDataList[index];
                  return InkWell(
                    child: Card(
                      margin: EdgeInsets.all(10),
                      color: Color(0xff800000),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FontAwesomeIcons.add,
                            size: 25,
                            color: Colors.white,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "${data.categoryName}",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 15),
                        ],
                      ),
                    ),
                    onTap: () {
                      if (data.categoryName == "Proforma Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdProformaInvoice);
                      } else if (data.categoryName == "Proje Bazlı Fatura") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdProjectBasedInvoice);
                      } else if (data.categoryName ==
                          "Standart Satış Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdStandartSalesInvoice);
                      } else if (data.categoryName == "Tahsilat Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdCollectionInvoice);
                      } else if (data.categoryName == "Bakım & Servis Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdOutgoingMaintenanceServiceInvoice);
                      } else if (data.categoryName == "Danışmanlık Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdConsultingInvoice);
                      } else if (data.categoryName == "Kira Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdOutgoingRentInvoice);
                      } else if (data.categoryName == "İade Faturası") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(
                            DetailScreenType.wulhdOutgoingReturnInvoice);
                      }
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
