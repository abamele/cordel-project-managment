import 'package:cordelprojectmanagement/providers/material-stock-tracking.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../providers/authNotifier-provider.dart';
import '../providers/mainscreen-change-notifier.dart';
import '../providers/user-role-provider.dart';

class MaterialStockTracking extends StatefulWidget {
  const MaterialStockTracking({super.key});

  @override
  State<MaterialStockTracking> createState() => _MaterialStockTrackingState();
}

class _MaterialStockTrackingState extends State<MaterialStockTracking> {
  int index = 0;

  // Function to show dialog for adding a new row
  void _showAddRowDialog() {
    TextEditingController stockNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Stok / Depo Ekle')),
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
                          Text("Kategori Stok Adı",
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
                          controller: stockNameController,
                          decoration: InputDecoration(
                            hintText: 'Kategori stok adı giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen kategori stok adı giriniz';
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
                  if (stockNameController.text.isEmpty) {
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
                    final materialStockTrackingProvider =
                        Provider.of<MaterialStockTrackingProvider>(context,
                            listen: false);

                    // Create a new invoice object
                    final newInvoice = {
                      'id': _uuid ?? '',
                      'stockName': stockNameController.text ?? '',
                    };

                    // Add to Firestore through the provider
                    await materialStockTrackingProvider
                        .addMaterialStockTracking(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Yeni stock kategorisi başarıyla eklendi')),
                    );
                    setState(() {
                      stockNameController.clear();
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
    TextEditingController stockNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Center(child: Text('Stok / Depo Ekle', style: TextStyle(fontSize: 16),)),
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
                          Text("Kategori Stok Adı",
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
                          controller: stockNameController,
                          decoration: InputDecoration(
                            hintText: 'Kategori stok adı giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen kategori stok adı giriniz';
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
                  if (stockNameController.text.isEmpty) {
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
                    final materialStockTrackingProvider =
                    Provider.of<MaterialStockTrackingProvider>(context,
                        listen: false);

                    // Create a new invoice object
                    final newInvoice = {
                      'id': _uuid ?? '',
                      'stockName': stockNameController.text ?? '',
                    };

                    // Add to Firestore through the provider
                    await materialStockTrackingProvider
                        .addMaterialStockTracking(newInvoice);

                    // Close the dialog
                    Navigator.of(context).pop();

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                          Text('Yeni stock kategorisi başarıyla eklendi')),
                    );
                    setState(() {
                      stockNameController.clear();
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
    MaterialStockTrackingProvider materialStockTrackingProvider =
        Provider.of(context);
    materialStockTrackingProvider.getMaterialStockTrackingData();

    final userProvider = Provider.of<UserRoleProvider>(context);
    final authNotifier = Provider.of<AuthNotifier>(context); // ADD THIS

    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      materialStockTrackingProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = materialStockTrackingProvider.canViewInvoice;
    final canCreate = materialStockTrackingProvider.canCreateInvoice;
    final canEdit = materialStockTrackingProvider.canEditInvoice;
    final canDelete = materialStockTrackingProvider.canDeleteInvoice;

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
              width: double.infinity,
              margin: EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Stok / Depo",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white),
                      ),
                      canCreate
                          ? Container(
                              margin: const EdgeInsets.all(8.0),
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.add,
                                              color: Colors.green,
                                              size: 12,
                                            ),
                                            Text("Yeni Ekle",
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
                            )
                          : SizedBox.shrink(),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Expanded(
                    child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // Number of items per row
                          crossAxisSpacing:
                              3.0, // Horizontal spacing between items
                          mainAxisSpacing:
                              3.0, // Vertical spacing between items
                          //childAspectRatio: 1.1, // Width/height ratio for each item
                        ),
                        itemCount: materialStockTrackingProvider
                            .getMaterialStockTrackingDataList.length,
                        itemBuilder: (context, index) {
                          final data = materialStockTrackingProvider
                              .getMaterialStockTrackingDataList[index];
                          return InkWell(
                            child: Column(
                              children: [
                                Card(
                                  margin: EdgeInsets.only(left: 10, right: 10),
                                  color: index == 0
                                      ? Colors.green
                                      : index == 1
                                          ? Colors.blue
                                          : Colors.red,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 10.0),
                                        child: Padding(
                                            padding: const EdgeInsets.all(10),
                                            child: Text(
                                              "${data.categoryName?.toUpperCase()}",
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight:
                                                      FontWeight.bold),
                                            )),
                                      ),
                                      Image.asset(
                                        "assets/stock.png",
                                        height: 60,
                                      ),
                                      Divider(),
                                      Container(
                                        padding: const EdgeInsets.all(8.0),
                                        margin: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(
                                              color: Colors
                                                  .red, // Outline border color
                                              width:
                                                  2.0, // Outline border width
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8.0)),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Daha fazla bilgi",
                                              style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 8),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                left: 10.0,
                                              ),
                                              child: Icon(
                                                Icons.arrow_forward,
                                                color: Colors.black,
                                                size: 8,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              Provider.of<MainScreenController>(context,
                                      listen: false)
                                  .showDetailScreen(
                                DetailScreenType.materialStockDetailsByCategory,
                                params: {
                                  'categoryName': data.categoryName
                                }, // Pass as params map
                              );
                            },
                          );
                        }),
                  )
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
              width: double.infinity,
              margin: EdgeInsets.all(10),
              child: Column(
                children: [
                  Card(
                      child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          "Stok / Depo",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      canCreate
                          ? InkWell(
                              child: Container(
                                padding: const EdgeInsets.all(10.0),
                                margin: const EdgeInsets.all(20.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      color:
                                          Colors.green, // Outline border color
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
                                      "Ekle ",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.green),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: _showAddRowDialog,
                            )
                          : SizedBox.shrink(),
                    ],
                  )),
                  SizedBox(
                    height: 20,
                  ),
                  Expanded(
                    child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, // Number of items per row
                          crossAxisSpacing:
                              3.0, // Horizontal spacing between items
                          mainAxisSpacing:
                              3.0, // Vertical spacing between items
                          //childAspectRatio: 1.1, // Width/height ratio for each item
                        ),
                        itemCount: materialStockTrackingProvider
                            .getMaterialStockTrackingDataList.length,
                        itemBuilder: (context, index) {
                          final data = materialStockTrackingProvider
                              .getMaterialStockTrackingDataList[index];
                          return InkWell(
                            child: Card(
                              margin:
                              EdgeInsets.only(left: 20, right: 20),
                              color: index == 0
                                  ? Colors.green
                                  : index == 1
                                  ? Colors.blue
                                  : Colors.red,
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding:
                                      const EdgeInsets.only(top: 10.0),
                                      child: Padding(
                                          padding:
                                          const EdgeInsets.only(
                                              top: 15,
                                              bottom: 20,
                                              left: 10),
                                          child: Text(
                                            "${data.categoryName?.toUpperCase()}",
                                            style: TextStyle(
                                                fontSize: 20,
                                                fontWeight:
                                                FontWeight.bold),
                                          )),
                                    ),
                                
                                    Image.asset(
                                      "assets/stock.png",
                                      height: 100,
                                    ),
                                    Divider(),
                                    Container(
                                      padding: const EdgeInsets.all(8.0),
                                      margin: const EdgeInsets.all(8.0),
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: Colors
                                                .red, // Outline border color
                                            width:
                                            2.0, // Outline border width
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(8.0)),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Daha fazla bilgi",
                                            style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 11),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 10.0,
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
                            onTap: () {
                              Provider.of<MainScreenController>(context,
                                  listen: false)
                                  .showDetailScreen(
                                DetailScreenType.materialStockDetailsByCategory,
                                params: {
                                  'categoryName': data.categoryName
                                }, // Pass as params map
                              );
                            },
                          );
                        }),
                  )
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
                            "Stok / Depo",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),
                        canCreate
                            ? InkWell(
                                child: Container(
                                  padding: const EdgeInsets.all(10.0),
                                  margin: const EdgeInsets.all(20.0),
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
                                        "Ekle ",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
                                ),
                                onTap: _showAddRowDialog,
                              )
                            : SizedBox.shrink(),
                      ],
                    )),
                  ),
                  Expanded(
                    child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, // Number of items per row
                          crossAxisSpacing: 10, // Horizontal spacing between items
                          mainAxisSpacing: 10, // Vertical spacing between items
                          childAspectRatio: 1.4, // Width/height ratio for each item
                        ),
                        itemCount: materialStockTrackingProvider
                            .getMaterialStockTrackingDataList.length,
                        itemBuilder: (context, index) {
                          final data = materialStockTrackingProvider
                              .getMaterialStockTrackingDataList[index];
                          return InkWell(
                            child: Container(
                              margin:
                                  EdgeInsets.only(left: 20, right: 20),
                              color: index == 0
                                  ? Colors.green
                                  : index == 1
                                      ? Colors.blue
                                      : Colors.red,
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 10.0),
                                    child: Padding(
                                        padding:
                                            const EdgeInsets.only(
                                                top: 15,
                                                bottom: 20,
                                                left: 10),
                                        child: Text(
                                          "${data.categoryName?.toUpperCase()}",
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight:
                                                  FontWeight.bold),
                                        )),
                                  ),

                                  Image.asset(
                                    "assets/stock.png",
                                    height: 100,
                                  ),
                                  Divider(),
                                  Container(
                                    padding: const EdgeInsets.all(8.0),
                                    margin: const EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                          color: Colors
                                              .red, // Outline border color
                                          width:
                                              2.0, // Outline border width
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(8.0)),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Daha fazla bilgi",
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 11),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 10.0,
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
                            onTap: () {
                              Provider.of<MainScreenController>(context,
                                      listen: false)
                                  .showDetailScreen(
                                DetailScreenType.materialStockDetailsByCategory,
                                params: {
                                  'categoryName': data.categoryName
                                }, // Pass as params map
                              );
                            },
                          );
                        }),
                  )
                ],
              ),
            ),
    );
  }
}
