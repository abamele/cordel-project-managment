import 'package:cordelprojectmanagement/providers/invoice-payment-provider.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../providers/authNotifier-provider.dart';
import '../providers/mainscreen-change-notifier.dart';
import '../providers/user-role-provider.dart';

class FinanceAndAccountingWidget extends StatefulWidget {
  const FinanceAndAccountingWidget({super.key});

  @override
  State<FinanceAndAccountingWidget> createState() =>
      _FinanceAndAccountingWidgetState();
}

class _FinanceAndAccountingWidgetState
    extends State<FinanceAndAccountingWidget> {
  int index = 0;

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController companyNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Firma Ekle')),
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
                          Text("Firma Adı",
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
                            hintText: 'Firma adı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen firma adı giriniz';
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
                  if (companyNameController.text.isEmpty) {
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
                    final invoicePaymentProvider =
                        Provider.of<InvoicePaymentProvider>(context,
                            listen: false);

                    // Create a new invoice object
                    final newInvoice = {
                      'id': _uuid ?? '',
                      'companyName':
                          companyNameController.text.toUpperCase() ?? '',
                      'incomingInvoice': 'GELEN FATURALAR',
                      'outgoingInvoice': 'GİDEN FATURALAR',
                    };

                    // Add to Firestore through the provider
                    await invoicePaymentProvider.addInvoicePayment(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Yeni Firma başarıyla eklendi')),
                    );

                    setState(() {
                      companyNameController.clear();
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
    TextEditingController companyNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Firma Ekle')),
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
                          Text("Firma Adı",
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
                            hintText: 'Firma adı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen firma adı giriniz';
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
                  if (companyNameController.text.isEmpty) {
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
                    final invoicePaymentProvider =
                        Provider.of<InvoicePaymentProvider>(context,
                            listen: false);

                    // Create a new invoice object
                    final newInvoice = {
                      'id': _uuid ?? '',
                      'companyName':
                          companyNameController.text.toUpperCase() ?? '',
                      'incomingInvoice': 'GELEN FATURALAR',
                      'outgoingInvoice': 'GİDEN FATURALAR',
                    };

                    // Add to Firestore through the provider
                    await invoicePaymentProvider.addInvoicePayment(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Yeni Firma başarıyla eklendi')),
                    );

                    setState(() {
                      companyNameController.clear();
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
    InvoicePaymentProvider invoicePaymentProvider = Provider.of(context);
    invoicePaymentProvider.getInvoicePaymentData();
    final userProvider = Provider.of<UserRoleProvider>(context);
    final authNotifier = Provider.of<AuthNotifier>(context); // ADD THIS
    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      invoicePaymentProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = invoicePaymentProvider.canViewIncoice;
    final canCreate = invoicePaymentProvider.canCreateIncoice;
    final canEdit = invoicePaymentProvider.canEditIncoice;
    final canDelete = invoicePaymentProvider.canDeleteIncoice;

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
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      margin: const EdgeInsets.all(10.0),
                      child: Text(
                        "Faturalar & Ödemeler",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.green,
                            width: 2.0,
                          ),
                          borderRadius: BorderRadius.circular(0)),
                      child: Row(
                        children: [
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
                                    Text("Firma Ekle",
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
                SizedBox(
                  height: 10,
                ),
                Expanded(
                  child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // Number of items per row
                        crossAxisSpacing:
                            3.0, // Horizontal spacing between items
                        mainAxisSpacing: 3.0, // Vertical spacing between items
                        //childAspectRatio: 1.6, // Width/height ratio for each item
                      ),
                      itemCount: invoicePaymentProvider
                          .getInvoicePaymentDataList.length,
                      itemBuilder: (context, index) {
                        final data = invoicePaymentProvider
                            .getInvoicePaymentDataList[index];
                        return InkWell(
                          child: Card(
                            margin: EdgeInsets.only(left: 10, right: 10),
                            color: data.categoryName == "CORDEL ENERJİ"
                                ? Colors.green
                                : Color(0xff800000),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${data.categoryName?.toUpperCase()}",
                                  style: TextStyle(
                                      color:
                                          data.categoryName == "CORDEL ENERJİ"
                                              ? Colors.black
                                              : Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "FATURA ve ÖDEMELER",
                                  style: TextStyle(
                                      color:
                                          data.categoryName == "CORDEL ENERJİ"
                                              ? Colors.black
                                              : Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          onTap: () {
                            if (data.incomingOutgoingInvoice ==
                                "Faturalar & Ödemeler") {
                              Provider.of<MainScreenController>(context,
                                      listen: false)
                                  .showDetailScreen(DetailScreenType
                                      .cordelIncomingOutgoingInvoice);
                            }
                            if (data.incomingOutgoingInvoice ==
                                "Faturalar & Ödemeler") {
                              Provider.of<MainScreenController>(context,
                                      listen: false)
                                  .showDetailScreen(DetailScreenType
                                      .cordelIncomingOutgoingInvoice);
                            }
                          },
                        );
                      }),
                ),
              ],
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
          : Column(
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
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 24),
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
                                "Firma Ekle",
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
                  child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // Number of items per row
                        crossAxisSpacing:
                            10, // Horizontal spacing between items
                        mainAxisSpacing: 10, // Vertical spacing between items
                        childAspectRatio:
                            1.6, // Width/height ratio for each item
                      ),
                      itemCount: invoicePaymentProvider
                          .getInvoicePaymentDataList.length,
                      itemBuilder: (context, index) {
                        final data = invoicePaymentProvider
                            .getInvoicePaymentDataList[index];
                        return InkWell(
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.4,
                            child: Card(
                              margin: EdgeInsets.only(left: 20, right: 20),
                              color: data.categoryName == "CORDEL ENERJİ"
                                  ? Colors.green
                                  : Color(0xff800000),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20.0),
                                    child: Padding(
                                        padding: const EdgeInsets.only(
                                            top: 15, bottom: 20, left: 10),
                                        child: Text(
                                          "${data.categoryName?.toUpperCase()}",
                                          style: TextStyle(
                                              color: data.categoryName ==
                                                      "CORDEL ENERJİ"
                                                  ? Colors.black
                                                  : Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                  ),
                                  Padding(
                                      padding: const EdgeInsets.only(
                                          top: 15, bottom: 20, left: 10),
                                      child: Text(
                                        "FATURA ve ÖDEMELER",
                                        style: TextStyle(
                                            color: data.categoryName ==
                                                    "CORDEL ENERJİ"
                                                ? Colors.black
                                                : Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  SizedBox(
                                    height: 15,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          onTap: () {
                            if (data.incomingOutgoingInvoice ==
                                "Faturalar & Ödemeler") {
                              Provider.of<MainScreenController>(context,
                                      listen: false)
                                  .showDetailScreen(DetailScreenType
                                      .cordelIncomingOutgoingInvoice);
                            }
                            if (data.incomingOutgoingInvoice ==
                                "Faturalar & Ödemeler") {
                              Provider.of<MainScreenController>(context,
                                      listen: false)
                                  .showDetailScreen(DetailScreenType
                                      .cordelIncomingOutgoingInvoice);
                            }
                          },
                        );
                      }),
                ),
              ],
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
          : Column(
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
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 24),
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
                                "Firma Ekle",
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
                  child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // Number of items per row
                        crossAxisSpacing:
                            10, // Horizontal spacing between items
                        mainAxisSpacing: 10, // Vertical spacing between items
                        childAspectRatio:
                            1.6, // Width/height ratio for each item
                      ),
                      itemCount: invoicePaymentProvider
                          .getInvoicePaymentDataList.length,
                      itemBuilder: (context, index) {
                        final data = invoicePaymentProvider
                            .getInvoicePaymentDataList[index];
                        return InkWell(
                          child: Container(
                            //width: MediaQuery.of(context).size.width * 0.4,
                            child: Container(
                              margin: EdgeInsets.only(left: 20, right: 20),
                              color: data.categoryName == "CORDEL ENERJİ"
                                  ? Colors.green
                                  : Color(0xff800000),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20.0),
                                    child: Padding(
                                        padding: const EdgeInsets.only(
                                            top: 15, bottom: 20, left: 10),
                                        child: Text(
                                          "${data.categoryName?.toUpperCase()}",
                                          style: TextStyle(
                                              color: data.categoryName ==
                                                      "CORDEL ENERJİ"
                                                  ? Colors.black
                                                  : Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        )),
                                  ),
                                  Padding(
                                      padding: const EdgeInsets.only(
                                          top: 15, bottom: 20, left: 10),
                                      child: Text(
                                        "FATURA ve ÖDEMELER",
                                        style: TextStyle(
                                            color: data.categoryName ==
                                                    "CORDEL ENERJİ"
                                                ? Colors.black
                                                : Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  SizedBox(
                                    height: 15,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          onTap: () {
                            if (data.categoryName == "CORDEL ENERJİ") {
                              if (data.incomingOutgoingInvoice ==
                                  "Faturalar & Ödemeler") {
                                Provider.of<MainScreenController>(context,
                                        listen: false)
                                    .showDetailScreen(DetailScreenType
                                        .cordelIncomingOutgoingInvoice);
                              }
                            }
                            if (data.categoryName == "WULHD") {
                              if (data.incomingOutgoingInvoice ==
                                  "Faturalar & Ödemeler") {
                                Provider.of<MainScreenController>(context,
                                        listen: false)
                                    .showDetailScreen(DetailScreenType
                                        .wulhdIncomingOutgoingInvoice);
                              }
                            }
                          },
                        );
                      }),
                ),
              ],
            ),
    );
  }
}
