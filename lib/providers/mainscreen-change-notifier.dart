import 'package:flutter/material.dart';

enum DetailScreenType {
  projectDetailsByCategory,
  customerDetails,
  materialStockDetailsByCategory,
  cordelIncomingOutgoingInvoice,
  cordelIncomingInvoice,
  cordelOutgoingInvoice,
  cordelInvoicePayment,
  cordelServiceInvoice,
  cordelRentInvoice,
  cordelProformaInvoice,
  cordelProjectBasedInvoice,
  cordelStandartSalesInvoice,
  cordelCollectionInvoice,
  cordelReturnInvoice,
  cordelMaintenanceServiceInvoice,
  cordelEnergyInvoice,
  cordelMaterialInvoice,
  cordelShippingInvoice,
  cordelFranchiseInvoice,
  cordelOutgoingMaintenanceServiceInvoice,
  cordelConsultingInvoice,
  cordelOutgoingRentInvoice,
  cordelOutgoingReturnInvoice,
  cordelCostAnalysisReport,
  cordelFinanceReport,
  wulhdIncomingOutgoingInvoice,
  wulhdIncomingInvoice,
  wulhdOutgoingInvoice,
  wulhdInvoicePayment,
  wulhdServiceInvoice,
  wulhdCollectionInvoice,
  wulhdProformaInvoice,
  wulhdProjectBasedInvoice,
  wulhdStandartSalesInvoice,
  wulhdRentInvoice,
  wulhdReturnInvoice,
  wulhdMaintenanceServiceInvoice,
  wulhdEnergyInvoice,
  wulhdMaterialInvoice,
  wulhdShippingInvoice,
  wulhdFranchiseInvoice,
  wulhdOutgoingMaintenanceServiceInvoice,
  wulhdConsultingInvoice,
  wulhdOutgoingRentInvoice,
  wulhdOutgoingReturnInvoice,
  wulhdCostAnalysisReport,
  wulhdFinanceReport,
  // Add more types as needed
}

class MainScreenController extends ChangeNotifier {
  int _selectedIndex = 0;
  DetailScreenType? _currentDetailScreen;
  Map<String, dynamic> _extraParams = {}; // Store extra parameters

  int get selectedIndex => _selectedIndex;
  DetailScreenType? get currentDetailScreen => _currentDetailScreen;
  Map<String, dynamic> get extraParams => _extraParams;
  List<DetailScreenType?> _navigationHistory = []; // Track navigation history

  // For side menu navigation
  void setSelectedIndex(int index) {
    _selectedIndex = index;
    _currentDetailScreen = null;
    _extraParams = {};
    _navigationHistory.clear(); // Clear history when using menu
    notifyListeners();
  }

  // To show any detail screen
  void showDetailScreen(DetailScreenType screenType,
      {Map<String, dynamic>? params}) {
    // Add current screen to history before navigating
    if (_currentDetailScreen != null) {
      _navigationHistory.add(_currentDetailScreen);
    }
    _currentDetailScreen = screenType;
    _extraParams = params ?? {};
    notifyListeners();
  }

  // To go back to previous screen
  void goBack() {
    if (_navigationHistory.isNotEmpty) {
      // Get the previous screen from history
      _currentDetailScreen = _navigationHistory.removeLast();
      notifyListeners();
    } else {
      // If no history, go back to main index stack
      returnToMainContent();
    }
  }

  // To return to main content
  void returnToMainContent() {
    _currentDetailScreen = null;
    _extraParams = {};
    _navigationHistory.clear();
    notifyListeners();
  }

  void clearDetailScreen() {
    _currentDetailScreen = null;
    notifyListeners();
  }
}
