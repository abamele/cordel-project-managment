import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-incoming-outgoing-invoice-provider.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mainscreen-change-notifier.dart';

class CordelIncomingOutgoingInvoice extends StatefulWidget {
  const CordelIncomingOutgoingInvoice({super.key});

  @override
  State<CordelIncomingOutgoingInvoice> createState() => _CordelIncomingOutgoingInvoiceState();
}

class _CordelIncomingOutgoingInvoiceState extends State<CordelIncomingOutgoingInvoice> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    CordelIncomingOutgoingInvoiceProvider cordelIncomingOutgoingInvoiceProvider = Provider.of(context);
    cordelIncomingOutgoingInvoiceProvider.getCordelIncomingInvoiceData();

    return Responsive(
      mobile: Column(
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
                        "Cordel Gelen Faturalar & Giden Faturalar",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 24),
                      ),
                    ),
                  ],
                )),
          ),
          SizedBox(height: 10,),
          Expanded(
            child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of items per row
                  crossAxisSpacing: 3.0, // Horizontal spacing between items
                  mainAxisSpacing: 3.0, // Vertical spacing between items
                  //childAspectRatio: 1.6, // Width/height ratio for each item
                ),
                itemCount: cordelIncomingOutgoingInvoiceProvider
                    .getCordelIncomingInvoiceDataList.length,
                itemBuilder: (context, index) {
                  final data = cordelIncomingOutgoingInvoiceProvider
                      .getCordelIncomingInvoiceDataList[index];
                  return InkWell(
                    child: Card(
                      margin: EdgeInsets.only(left: 10, right: 10),
                      color: data.incomingOutgoingInvoice == "GELEN FATURALAR"
                          ? Colors.white
                          : Colors.white,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 15, bottom: 20, left: 10),
                              child: Text(
                                "CORDEL ENERJİ",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              )),
                          Text(
                            "${data.incomingOutgoingInvoice?.toUpperCase()}",
                            style: TextStyle(
                                color: data.incomingOutgoingInvoice ==
                                    "GELEN FATURALAR"
                                    ? Colors.black
                                    : Colors.black,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    onTap: () {
                      if (data.incomingOutgoingInvoice == "GELEN FATURALAR") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(DetailScreenType
                            .cordelIncomingInvoice);
                      }
                      if (data.incomingOutgoingInvoice == "GİDEN FATURALAR") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(DetailScreenType
                            .cordelOutgoingInvoice);
                      }
                    },
                  );
                }),
          ),
        ],
      ),
      tablet: Column(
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
                        "Cordel Gelen Faturalar & Giden Faturalar",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 24),
                      ),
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
                  2, // Width/height ratio for each item
                ),
                itemCount: cordelIncomingOutgoingInvoiceProvider
                    .getCordelIncomingInvoiceDataList.length,
                itemBuilder: (context, index) {
                  final data = cordelIncomingOutgoingInvoiceProvider
                      .getCordelIncomingInvoiceDataList[index];
                  return InkWell(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.4,
                      child: Card(
                        margin: EdgeInsets.only(left: 20, right: 20),
                        color: data.incomingOutgoingInvoice == "GELEN FATURALAR"
                            ? Colors.white
                            : Colors.white,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 20.0),
                              child: Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15, bottom: 20, left: 10),
                                  child: Text(
                                    "${data.incomingOutgoingInvoice?.toUpperCase()}",
                                    style: TextStyle(
                                        color: data.incomingOutgoingInvoice ==
                                            "GELEN FATURALAR"
                                            ? Colors.black
                                            : Colors.black,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
                                  )),
                            ),
                          ],
                        ),
                      ),
                    ),
                    onTap: () {
                      if (data.incomingOutgoingInvoice == "GELEN FATURALAR") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(DetailScreenType
                            .cordelIncomingInvoice);
                      }
                      if (data.incomingOutgoingInvoice == "GİDEN FATURALAR") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(DetailScreenType
                            .cordelOutgoingInvoice);
                      }
                    },
                  );
                }),
          ),
        ],
      ),
      desktop: Column(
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
                        "Cordel Gelen Faturalar & Giden Faturalar",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 24),
                      ),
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
                  childAspectRatio: 2, // Width/height ratio for each item
                ),
                itemCount: cordelIncomingOutgoingInvoiceProvider
                    .getCordelIncomingInvoiceDataList.length,
                itemBuilder: (context, index) {
                  final data = cordelIncomingOutgoingInvoiceProvider
                      .getCordelIncomingInvoiceDataList[index];
                  return InkWell(
                    child: Container(
                      //width: MediaQuery.of(context).size.width * 0.4,
                      child: Container(
                        margin: EdgeInsets.only(left: 20, right: 20),
                        color: Colors.green,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 20.0),
                              child: Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15, bottom: 20, left: 10),
                                  child: Text(
                                    "${data.incomingOutgoingInvoice?.toUpperCase()}",
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
                                  )),
                            ),
                          ],
                        ),
                      ),
                    ),
                    onTap: () {
                      if (data.incomingOutgoingInvoice == "GELEN FATURALAR") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(DetailScreenType
                            .cordelIncomingInvoice);
                      }
                      if (data.incomingOutgoingInvoice == "GİDEN FATURALAR") {
                        Provider.of<MainScreenController>(context,
                            listen: false)
                            .showDetailScreen(DetailScreenType
                            .cordelOutgoingInvoice);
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
