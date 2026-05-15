import 'package:badges/badges.dart' as badges;
import 'package:cordelprojectmanagement/screens/wulhd-incoming-outgoing-invoice.dart';
import 'package:cordelprojectmanagement/screens/wulhd-invoices/wulhd-incoming-invoice.dart';
import 'package:cordelprojectmanagement/screens/wulhd-invoices/wulhd-incoming-outgoing-invoice.dart';
import 'package:cordelprojectmanagement/screens/wulhd-invoices/wulhd-outgoing-invoice.dart';
import 'package:cordelprojectmanagement/widgets/cordel-invoice-widget/cordel-abone-invoice-widget.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:cordelprojectmanagement/widgets/cordel-invoice-widget/cordel-collection-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/cordel-invoice-widget/cordel-project-based-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/cordel-invoice-widget/cordel-service-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/cordel-invoice-widget/cordel-standart-sales-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/dashboard-widget.dart';
import 'package:cordelprojectmanagement/screens/expedition.dart';
import 'package:cordelprojectmanagement/screens/report.dart';
import 'package:cordelprojectmanagement/screens/offers.dart';
import 'package:cordelprojectmanagement/widgets/project-widget.dart';
import 'package:cordelprojectmanagement/widgets/side-menu-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-abone-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-collection-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-proforma-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-project-based-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-rent-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-return-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-service-invoice-widget.dart';
import 'package:cordelprojectmanagement/widgets/wulhd-invoice-widget/wulhd-standart-sales-invoice-widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/mainscreen-change-notifier.dart';
import '../services/auth-services.dart';
import '../widgets/cordel-invoice-widget/cordel-proforma-invoice-widget.dart';
import '../widgets/cordel-invoice-widget/cordel-rent-invoice-widget.dart';
import '../widgets/cordel-invoice-widget/cordel-return-invoice-widget.dart';
import '../widgets/manager-side-menu.dart';
import '../widgets/material-stock-tracking-details-widget.dart';
import 'cordel-invoices/cordel-incoming-ivoice.dart';
import 'cordel-invoices/cordel-incoming-outgoing-invoice.dart';
import 'cordel-invoices/cordel-outgoing-invoice.dart';
import 'cost-analysis-report.dart';
import 'finance-report.dart';
import 'invoice-payment.dart';
import 'task-kanban-board.dart';
import 'material-stock-tracking.dart';
import 'maintenance-service.dart';

class ManagerDashboad extends StatefulWidget {
  const ManagerDashboad({super.key});

  @override
  State<ManagerDashboad> createState() => _ManagerDashboadState();
}

class _ManagerDashboadState extends State<ManagerDashboad> {
  Authentication _authentication = new Authentication();

  final List<Widget> _pages = [
    DashboardWidget(),
    ProjectWidget(),
    OffersWidget(),
    KanbanBoard(),
    Expedition(),
    MaintenanceServiceWidget(),
    Divider(),
    MaterialStockTracking(),
    ReportWidget(),
    FinanceAndAccountingWidget(),
    CostAnalysisReport(),
    FinanceReport(),
    //SettingsWidget(),
    //ManagersWidget(),
  ];

  Widget _buildDetailScreen(DetailScreenType? screenType) {
    final controller = Provider.of<MainScreenController>(context);

    switch (screenType) {
      case DetailScreenType.materialStockDetailsByCategory:
        return MaterialStockTrackingDetailsWidget(
          categoryFilter: controller.extraParams['categoryName'],
        );
      case DetailScreenType.cordelInvoicePayment:
        return const CordelAboneInvoiceWidget();
      case DetailScreenType.cordelIncomingOutgoingInvoice:
        return const CordelIncomingOutgoingInvoice();
      case DetailScreenType.cordelIncomingInvoice:
        return const CordelIncomingInvoice();
      case DetailScreenType.cordelOutgoingInvoice:
        return const CordelOutgoingInvoice();
      case DetailScreenType.cordelServiceInvoice:
        return const CordelServiceInvoiceWidget();
      case DetailScreenType.cordelRentInvoice:
        return const CordelRentInvoiceWidget();
      case DetailScreenType.cordelProformaInvoice:
        return const CordelProformaInvoiceWidget();
      case DetailScreenType.cordelProjectBasedInvoice:
        return const CordelProjectBasedInvoiceWidget();
      case DetailScreenType.cordelStandartSalesInvoice:
        return const CordelStandartSalesInvoiceWidget();
      case DetailScreenType.cordelCollectionInvoice:
        return const CordelCollectionInvoiceWidget();
      case DetailScreenType.cordelReturnInvoice:
        return const CordelReturnInvoiceWidget();
      case DetailScreenType.wulhdIncomingOutgoingInvoice:
        return const WulhdIncomingOutgoingInvoice();
      case DetailScreenType.wulhdIncomingInvoice:
        return const WulhdIncomingInvoice();
      case DetailScreenType.wulhdOutgoingInvoice:
        return const WulhdOutgoingInvoice();
      case DetailScreenType.wulhdInvoicePayment:
        return const WulhdAboneInvoiceWidget();
      case DetailScreenType.wulhdServiceInvoice:
        return const WulhdServiceInvoiceWidget();
      case DetailScreenType.wulhdCollectionInvoice:
        return const WulhdCollectionInvoiceWidget();
      case DetailScreenType.wulhdProformaInvoice:
        return const WulhdProformaInvoiceWidget();
      case DetailScreenType.wulhdProjectBasedInvoice:
        return const WulhdProjectBasedInvoiceWidget();
      case DetailScreenType.wulhdStandartSalesInvoice:
        return const WulhdStandartSalesInvoiceWidget();
      case DetailScreenType.wulhdRentInvoice:
        return const WulhdRentInvoiceWidget();
      case DetailScreenType.wulhdReturnInvoice:
        return const WulhdReturnInvoiceWidget();
      case DetailScreenType.cordelCostAnalysisReport:
        return Container();
      case DetailScreenType.cordelFinanceReport:
        return Container();
      case DetailScreenType.wulhdCostAnalysisReport:
        return Container();
      case DetailScreenType.wulhdFinanceReport:
        return Container();
      default:
        return IndexedStack(
          index: Provider.of<MainScreenController>(context).selectedIndex,
          children: _pages,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isLargeScreen(context);
    final controller = Provider.of<MainScreenController>(context);

    return Scaffold(
      backgroundColor: const Color(0xff161f46),
      appBar: isDesktop
          ? AppBar(
              backgroundColor: const Color(0xff161f46),
              title: Text(
                "Cordel İş Takip Sistemi",
                style: GoogleFonts.russoOne(color: Colors.white),
              ),
              iconTheme: IconThemeData(color: Colors.white),
              actions: [
                IconButton(
                  icon: Icon(
                    Icons.email_outlined,
                    size: 30,
                  ),
                  onPressed: () {},
                ),
                SizedBox(
                  width: 70,
                ),
                badges.Badge(
                  position: badges.BadgePosition.topEnd(top: 2, end: 5),
                  badgeContent: Text(
                    '0',
                    style: TextStyle(color: Colors.white),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.notifications_none,
                      size: 30,
                    ),
                    onPressed: () {},
                  ),
                ),
                SizedBox(
                  width: 70,
                ),
                PopupMenuButton<String>(
                  icon: CircleAvatar(
                    backgroundImage: AssetImage('assets/aba_img.png'),
                    // Replace with user's profile image if available
                  ),
                  onSelected: (value) {
                    if (value == 'logout') {
                    } else if (value == 'profile') {
                      // Navigate to profile page
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'profile',
                      child: Text('Profilim'),
                    ),
                    PopupMenuItem(
                      value: 'logout',
                      child: Text('Çıkış Yap'),
                      onTap: () async {
                        await _authentication.signOut(context);
                      },
                    ),
                  ],
                ),
              ],
            )
          : AppBar(
              backgroundColor: const Color(0xff161f46),
              title: const Text(
                "Cordel İş Takip Sistemi",
                style: TextStyle(color: Colors.white, fontSize: 14.0),
              ),
              iconTheme: IconThemeData(color: Colors.white),
              actions: [
                /*badges.Badge(
            position: badges.BadgePosition.topEnd(top: 2,end: 5),
            badgeContent: Text(
              '0',
              style: TextStyle(color: Colors.white),
            ),
            child: IconButton(
              icon: Icon(Icons.email_outlined, size: 30,),
              onPressed: () {},
            ),
          ),*/
                SizedBox(
                  width: 70,
                ),
                badges.Badge(
                  position: badges.BadgePosition.topEnd(top: 2, end: 5),
                  badgeContent: Text(
                    '0',
                    style: TextStyle(color: Colors.white),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.notifications_none,
                      size: 25,
                    ),
                    onPressed: () {},
                  ),
                ),
                /*SizedBox(width: 40,),
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundImage: AssetImage('assets/aba_img.png'),
              // Replace with user's profile image if available
            ),
            onSelected: (value) {
              if (value == 'logout') {
                //_showLogoutDialog(context);
              } else if (value == 'profile') {
                // Navigate to profile page
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Text('Profilim'),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Text('Çıkış Yap'),
              ),
            ],
          ),*/
              ],
            ),
      drawer: !isDesktop
          ? SizedBox(
              width: 250,
              child: SideMenuWidget(
                onItemSelected: (index) {
                  controller.setSelectedIndex(index);
                },
              ),
            )
          : null,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/background_image.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              if (isDesktop)
                Expanded(
                  flex: 2,
                  child: ManagerSideMenuWidget(
                    onItemSelected: (index) {
                      controller.setSelectedIndex(index);
                    },
                  ),
                ),
              Expanded(
                flex: 9,
                child: _buildDetailScreen(controller.currentDetailScreen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
