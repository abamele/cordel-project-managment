import 'package:cordelprojectmanagement/providers/activity-provider.dart';
import 'package:cordelprojectmanagement/providers/authNotifier-provider.dart';
import 'package:cordelprojectmanagement/providers/category-project-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-abone-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-collection-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-consulting-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-energy-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-incoming-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-incoming-outgoing-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-invoice-payment-managment-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-maintenace-service-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-material-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-outgoing-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-outgoing-maintenance-service-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-outgoing-rent-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-outgoing-return-invoice.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-shipping-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/franchise-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/expedition-provider.dart';
import 'package:cordelprojectmanagement/providers/invoice-payment-provider.dart';
import 'package:cordelprojectmanagement/providers/kanban-task-provider.dart';
import 'package:cordelprojectmanagement/providers/mainscreen-change-notifier.dart';
import 'package:cordelprojectmanagement/providers/maintenance-service-provider.dart';
import 'package:cordelprojectmanagement/providers/material-stock-provider.dart';
import 'package:cordelprojectmanagement/providers/material-stock-tracking.dart';
import 'package:cordelprojectmanagement/providers/offer-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-proforma-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-project-based-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/project-list-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-rent-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-return-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-service-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/cordel-invoices-providers/cordel-standart-sales-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/project-provider.dart';
import 'package:cordelprojectmanagement/providers/task-provider.dart';
import 'package:cordelprojectmanagement/providers/user-role-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-abone-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-collection-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-consulting-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-energy-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-franchise-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-incoming-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-incoming-outgoing-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-maintenance-service-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-material-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-outgoing-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-outgoing-maintenance-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-outgoing-rent-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-outgoing-return-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-proforma-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-project-based-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-rent-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-return-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-service-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-shipping-invoice-provider.dart';
import 'package:cordelprojectmanagement/providers/wulhd-invoices-providers/wulhd-standart-sales-invoice-provider.dart';
import 'package:cordelprojectmanagement/screens/accounting-dashboard.dart';
import 'package:cordelprojectmanagement/screens/login-page.dart';
import 'package:cordelprojectmanagement/screens/main-screen.dart';
import 'package:cordelprojectmanagement/screens/manager-dashboard.dart';
import 'package:cordelprojectmanagement/screens/purchasing-dashboard.dart';
import 'package:cordelprojectmanagement/screens/technician-dashboard.dart';
import 'package:cordelprojectmanagement/screens/internal-dashboard.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:provider/provider.dart';

void main() async{
  await Hive.initFlutter("localdatabase");
  await Hive.openBox("userbox");
  // await Hive.openBox("rememberbox");
  // Hive.box("rememberbox").clear();
  // Hive.box("userbox").clear();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: FirebaseOptions(
          apiKey: "AIzaSyATfU0-RQ6m7xwLJw0AVUkltciAmQ3dOao",
          authDomain: "cordelenerjidb.firebaseapp.com",
          projectId: "cordelenerjidb",
          storageBucket: "cordelenerjidb.firebasestorage.app",
          messagingSenderId: "274434388342",
          appId: "1:274434388342:web:1df2341f48f8a82fcb4a57",
          measurementId: "G-PJM2GYSVJN"
      ));
  runApp(const MyApp());
  /*runApp(
    ChangeNotifierProvider(
      create: (context) => MainScreenController(),
      child: const MyApp(),
    ),
  );*/
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MainScreenController>(
            create: (context) => MainScreenController()),
        ChangeNotifierProvider<CategoryProjectProvider>(
            create: (context) => CategoryProjectProvider()),
        ChangeNotifierProvider<ExpeditionProvider>(
            create: (context) => ExpeditionProvider()),
        ChangeNotifierProvider<CordelInvoicePaymentManagmentProvider>(
            create: (context) => CordelInvoicePaymentManagmentProvider()),
        ChangeNotifierProvider<CordelAboneInvoiceProvider>(
            create: (context) => CordelAboneInvoiceProvider()),
        ChangeNotifierProvider<CordelServiceInvoiceProvider>(
            create: (context) => CordelServiceInvoiceProvider()),
        ChangeNotifierProvider<CordelRentInvoiceProvider>(
            create: (context) => CordelRentInvoiceProvider()),
        ChangeNotifierProvider<CordelProformaInvoiceProvider>(
            create: (context) => CordelProformaInvoiceProvider()),
        ChangeNotifierProvider<ProjectBasedInvoiceProvider>(
            create: (context) => ProjectBasedInvoiceProvider()),
        ChangeNotifierProvider<CordelStandartSalesInvoiceProvider>(
            create: (context) => CordelStandartSalesInvoiceProvider()),
        ChangeNotifierProvider<CordelCollectionInvoiceProvider>(
            create: (context) => CordelCollectionInvoiceProvider()),
        ChangeNotifierProvider<CordelReturnInvoiceProvider>(
            create: (context) => CordelReturnInvoiceProvider()),
        ChangeNotifierProvider<MaintenanceServiceProvider>(
            create: (context) => MaintenanceServiceProvider()),
        ChangeNotifierProvider<MaterialStockProvider>(
            create: (context) => MaterialStockProvider()),
        ChangeNotifierProvider<InvoicePaymentProvider>(
            create: (context) => InvoicePaymentProvider()),
        ChangeNotifierProvider<MaterialStockTrackingProvider>(
            create: (context) => MaterialStockTrackingProvider()),
        ChangeNotifierProvider<OfferProvider>(
            create: (context) => OfferProvider()),
        ChangeNotifierProvider<ProjectListProvider>(
            create: (context) => ProjectListProvider()),
        ChangeNotifierProvider<ProjectProvider>(
            create: (context) => ProjectProvider()),
        ChangeNotifierProvider<TaskProvider>(
            create: (context) => TaskProvider()),
        ChangeNotifierProvider<KanbanTakProvider>(
            create: (context) => KanbanTakProvider()),
        ChangeNotifierProvider<WulhdAboneInvoiceProvider>(
            create: (context) => WulhdAboneInvoiceProvider()),
        ChangeNotifierProvider<WulhdServiceInvoiceProvider>(
            create: (context) => WulhdServiceInvoiceProvider()),
        ChangeNotifierProvider<WulhdCollectionInvoiceProvider>(
            create: (context) => WulhdCollectionInvoiceProvider()),
        ChangeNotifierProvider<WulhdProformaInvoiceProvider>(
            create: (context) => WulhdProformaInvoiceProvider()),
        ChangeNotifierProvider<WulhdProjectBasedInvoiceProvider>(
            create: (context) => WulhdProjectBasedInvoiceProvider()),
        ChangeNotifierProvider<WulhdStandartSalesInvoiceProvider>(
            create: (context) => WulhdStandartSalesInvoiceProvider()),
        ChangeNotifierProvider<WulhdRentInvoiceProvider>(
            create: (context) => WulhdRentInvoiceProvider()),
        ChangeNotifierProvider<WulhdReturnInvoiceProvider>(
            create: (context) => WulhdReturnInvoiceProvider()),
        ChangeNotifierProvider<ActivityProvider>(
            create: (context) => ActivityProvider()),
        ChangeNotifierProvider<AuthNotifier>(
            create: (context) => AuthNotifier()),
        ChangeNotifierProvider<UserRoleProvider>(
            create: (context) => UserRoleProvider()),
        ChangeNotifierProvider<CordelIncomingOutgoingInvoiceProvider>(
            create: (context) => CordelIncomingOutgoingInvoiceProvider()),
        ChangeNotifierProvider<CordelIncomingInvoiceProvider>(
            create: (context) => CordelIncomingInvoiceProvider()),
        ChangeNotifierProvider<CordelOutgoingInvoiceProvider>(
            create: (context) => CordelOutgoingInvoiceProvider()),
        ChangeNotifierProvider<WulhdIncomingOutgoingInvoiceProvider>(
            create: (context) => WulhdIncomingOutgoingInvoiceProvider()),
        ChangeNotifierProvider<WulhdIncomingInvoiceProvider>(
            create: (context) => WulhdIncomingInvoiceProvider()),
        ChangeNotifierProvider<WulhdOutgoingInvoiceProvider>(
            create: (context) => WulhdOutgoingInvoiceProvider()),
        ChangeNotifierProvider<CordelMaintenanceServiceInvoiceProvider>(
            create: (context) => CordelMaintenanceServiceInvoiceProvider()),
        ChangeNotifierProvider<CordelEnergyInvoiceProvider>(
            create: (context) => CordelEnergyInvoiceProvider()),
        ChangeNotifierProvider<CordelMaterialInvoiceProvider>(
            create: (context) => CordelMaterialInvoiceProvider()),
        ChangeNotifierProvider<CordelShippingInvoiceProvider>(
            create: (context) => CordelShippingInvoiceProvider()),
        ChangeNotifierProvider<CordelFranchiseInvoiceProvider>(
            create: (context) => CordelFranchiseInvoiceProvider()),
        ChangeNotifierProvider<CordelOutgoingMaintenanceServiceInvoiceProvider>(
            create: (context) => CordelOutgoingMaintenanceServiceInvoiceProvider()),
        ChangeNotifierProvider<CordelConsultingInvoiceProvider>(
            create: (context) => CordelConsultingInvoiceProvider()),
        ChangeNotifierProvider<CordelOutgoingRentInvoiceProvider>(
            create: (context) => CordelOutgoingRentInvoiceProvider()),
        ChangeNotifierProvider<CordelOutgoingReturnInvoiceProvider>(
            create: (context) => CordelOutgoingReturnInvoiceProvider()),

        ChangeNotifierProvider<WulhdMaintenanceServiceInvoiceProvider>(
            create: (context) => WulhdMaintenanceServiceInvoiceProvider()),
        ChangeNotifierProvider<WulhdEnergyInvoiceProvider>(
            create: (context) => WulhdEnergyInvoiceProvider()),
        ChangeNotifierProvider<WulhdMaterialInvoiceProvider>(
            create: (context) => WulhdMaterialInvoiceProvider()),
        ChangeNotifierProvider<WulhdShippingInvoiceProvider>(
            create: (context) => WulhdShippingInvoiceProvider()),
        ChangeNotifierProvider<WulhdConsultingInvoiceProvider>(
            create: (context) => WulhdConsultingInvoiceProvider()),
        ChangeNotifierProvider<WulhdFranchiseInvoiceProvider>(
            create: (context) => WulhdFranchiseInvoiceProvider()),
        ChangeNotifierProvider<WulhdOutgoingMaintenanceServiceInvoiceProvider>(
            create: (context) => WulhdOutgoingMaintenanceServiceInvoiceProvider()),
        ChangeNotifierProvider<WulhdOutgoingRentInvoiceProvider>(
            create: (context) => WulhdOutgoingRentInvoiceProvider()),
        ChangeNotifierProvider<WulhdOutgoingReturnInvoiceProvider>(
            create: (context) => WulhdOutgoingReturnInvoiceProvider()),

      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        //home:  MainScreen(),
        routes: {
          "/login": (context) => LoginPage(),
          "/admin-dashboard": (context) => AdminScreen(),
          "/technician-dashboard": (context) => TechnicianDashboad(),
          "/manager-dashboard": (context) => ManagerDashboad(),
          "/accounting-dashboard": (context) => AccountingDashboad(),
          "/internal-dashboard": (context) => InternalDashboad(),
          "/purchasing-dashboard": (context) => PurchasingDashboad(),
        },
        initialRoute: "/login",
      ),
    );
  }

}

