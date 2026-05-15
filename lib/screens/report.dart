import 'package:cordelprojectmanagement/models/meeting.dart';
import 'package:cordelprojectmanagement/providers/expedition-provider.dart';
import 'package:cordelprojectmanagement/providers/maintenance-service-provider.dart';
import 'package:cordelprojectmanagement/screens/projects/project-list-model.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../models/chart-data.dart';
import '../models/kanban-column.dart';
import '../models/kanban-task.dart';
import '../models/maintenance-service.dart';
import '../models/material-stock.dart';
import '../models/offer.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/kanban-task-provider.dart';
import '../providers/material-stock-provider.dart';
import '../providers/offer-provider.dart';
import '../providers/project-list-provider.dart';
import '../providers/project-provider.dart';
import '../providers/task-provider.dart';

class WeeklyData {
  final int currentWeekCount;
  final int previousWeekCount;

  WeeklyData(this.currentWeekCount, this.previousWeekCount);

  double get percentageChange {
    if (previousWeekCount == 0 && currentWeekCount == 0) return 0.0;
    if (previousWeekCount == 0) return 100.0; // Any growth from zero is +100%

    double change =
        ((currentWeekCount - previousWeekCount) / previousWeekCount * 100);

    // Cap at +100% for increases and -100% for decreases
    if (change > 100) return 100;
    if (change < -100) return -100;
    return change;
  }

  bool get isIncrease => percentageChange >= 0;
}

class ReportWidget extends StatefulWidget {
  const ReportWidget({super.key});

  @override
  State<ReportWidget> createState() => _ReportWidgetState();
}

class _ReportWidgetState extends State<ReportWidget> {
  String? _selectedWeek;
  final List<String> weekDates = [];
  int _selectedIndex = 0;

  late WeeklyData _projectsData;
  late WeeklyData _offersData;
  late WeeklyData _tasksData;
  late WeeklyData _materialsData;
  late WeeklyData _maintenanceData;
  late WeeklyData _expeditionData;

  @override
  void initState() {
    super.initState();
    // Initialize empty
    weekDates.clear();

    // Get all records first
    final allRecords = [
      ...Provider.of<ProjectListProvider>(context, listen: false)
          .getProjectDataList,
      ...Provider.of<OfferProvider>(context, listen: false).getOfferDataList
    ];

    // Generate weeks with records (this will include "All Weeks" once)
    weekDates.addAll(_generateWeekDatesWithRecords(allRecords));

    // Initialize data
    _projectsData = WeeklyData(0, 0);
    _offersData = WeeklyData(0, 0);
    _tasksData = WeeklyData(0, 0);
    _materialsData = WeeklyData(0, 0);
    _maintenanceData = WeeklyData(0, 0);
    _expeditionData = WeeklyData(0, 0);

    _selectedWeek = "All Weeks";
  }

  List<String> _generateWeekDatesWithRecords(List<dynamic> allRecords) {
    final now = DateTime.now();
    final List<String> weeks = [];
    weeks.add("All Weeks"); // Add this only once here

    final currentMonday =
        now.subtract(Duration(days: now.weekday - DateTime.monday));

    for (int i = 4; i > 0; i--) {
      final date = currentMonday.subtract(Duration(days: 7 * i));
      final weekRange = WeekRange.fromMonday(date, allRecords);
      if (weekRange.hasRecords) {
        weeks.add(DateFormat('dd/MM/yyyy').format(date));
      }
    }

    // Current week
    final currentWeekRange = WeekRange.fromMonday(currentMonday, allRecords);
    if (currentWeekRange.hasRecords) {
      weeks.add(DateFormat('dd/MM/yyyy').format(currentMonday));
    }

    // Next week
    final nextWeek = currentMonday.add(const Duration(days: 7));
    final nextWeekRange = WeekRange.fromMonday(nextWeek, allRecords);
    if (nextWeekRange.hasRecords) {
      weeks.add(DateFormat('dd/MM/yyyy').format(nextWeek));
    }

    return weeks;
  }

  WeekRange? _getSelectedWeekRange() {
    if (_selectedWeek == null || _selectedWeek == "All Weeks") return null;
    try {
      final monday = DateFormat('dd/MM/yyyy').parse(_selectedWeek!);
      final pazar = monday.subtract(const Duration(days: 1));
      return WeekRange(pazar, monday);
    } catch (e) {
      return null;
    }
  }

  DateTime? _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateFormat('dd/MM/yyyy').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  List<ProjectModel> _filterProjects(List<ProjectModel> allProjects) {
    if (_selectedWeek == "All Weeks") return allProjects;
    final weekRange = _getSelectedWeekRange();
    if (weekRange == null) return allProjects;

    return allProjects.where((project) {
      final projectDate = _parseDate(project.constructionDate);
      return weekRange.contains(projectDate);
    }).toList();
  }

  List<Offer> _filterOffers(List<Offer> allOffers) {
    if (_selectedWeek == "All Weeks") return allOffers;
    final weekRange = _getSelectedWeekRange();
    if (weekRange == null) return allOffers;

    return allOffers.where((offer) {
      final offerDate = _parseDate(offer.offerDate);
      return weekRange.contains(offerDate);
    }).toList();
  }

  List<TaskModel> _filterTasks(List<TaskModel> allTasks) {
    if (_selectedWeek == "All Weeks") return allTasks;
    final weekRange = _getSelectedWeekRange();
    if (weekRange == null) return allTasks;

    return allTasks.where((task) {
      final taskDate = _parseDate(task.date);
      return weekRange.contains(taskDate);
    }).toList();
  }

  List<MaterialStock> _filterMaterials(List<MaterialStock> allMaterials) {
    if (_selectedWeek == "All Weeks") return allMaterials;
    final weekRange = _getSelectedWeekRange();
    if (weekRange == null) return allMaterials;

    return allMaterials.where((material) {
      final materialDate = _parseDate(material.date);
      return weekRange.contains(materialDate);
    }).toList();
  }

  List<MaintenanceService> _filterMaintenance(
      List<MaintenanceService> allServices) {
    if (_selectedWeek == "All Weeks") return allServices;
    final weekRange = _getSelectedWeekRange();
    if (weekRange == null) return allServices;

    return allServices.where((service) {
      final serviceDate =
          _parseDate(service.date) ?? _parseDate(service.createdAt);
      return weekRange.contains(serviceDate);
    }).toList();
  }

  List<Meeting> _filterExpedition(List<Meeting> meeting) {
    if (_selectedWeek == "All Weeks") return meeting;
    final weekRange = _getSelectedWeekRange();
    if (weekRange == null) return meeting;

    return meeting.where((data) {
      final serviceDate = _parseDate(data.eventID) ?? _parseDate(data.eventID);
      return weekRange.contains(serviceDate);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    ProjectProvider projectProvider = Provider.of(context);
    projectProvider.getProjectData();
    OfferProvider offerProvider = Provider.of(context);
    offerProvider.getOfferData();

    KanbanTakProvider kanbanTakProvider = Provider.of(context);
    kanbanTakProvider.fetchKanbanData();

    MaterialStockProvider materialStockProvider = Provider.of(context);
    materialStockProvider.getMaterialStockData();
    MaintenanceServiceProvider maintenanceServiceProvider =
        Provider.of(context);
    maintenanceServiceProvider.getMaintenanceServiceData();
    ExpeditionProvider expeditionProvider = Provider.of(context);
    expeditionProvider.getMeetingData();

    final projects = _filterProjects(projectProvider.getProjectDataList);
    final offers = _filterOffers(offerProvider.getOfferDataList);
    final materials =
        _filterMaterials(materialStockProvider.getMaterialStockDataList);
    final maintenance = _filterMaintenance(
        maintenanceServiceProvider.getMaintenanceServiceDataList);

    // DÜZELTME: KanbanTakProvider'dan tüm görevleri al
    final allTasks = _getAllTasksFromKanban(kanbanTakProvider.columns);
    final taskStateData = _calculateTaskStateData(allTasks);

    final totalProjects = projects.length;
    final totalOffers = offers.length;
    final totalMaterials = materials.length;
    final totalMaintenanceService = maintenance.length;

    final projectStateData = _calculateProjectStateData(projects);
    final offerStateData = _calculateOfferStateData(offers);

    return Responsive(
      mobile: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 20),
                    child: Text(
                      "Raporlar",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white),
                    ),
                  ),
                  Container(
                    width: 140,
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                    margin: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(color: Colors.white),
                    child: DropdownButtonFormField(
                      dropdownColor: Colors.white,
                      iconDisabledColor: Colors.black,
                      iconEnabledColor: Colors.black,
                      isDense: true,
                      isExpanded: true,
                      hint: Text("Hafta Seç"),
                      value: _selectedWeek,
                      items: weekDates.map((date) {
                        if (date == "All Weeks") {
                          return DropdownMenuItem<String>(
                            value: date,
                            child: Text('Tüm Haftalar'),
                          );
                        }

                        final weekNumber = weekDates.indexOf(date);
                        final isFuture =
                            _parseDate(date)!.isAfter(DateTime.now());

                        return DropdownMenuItem<String>(
                          value: date,
                          enabled: !isFuture,
                          child: Text(
                            isFuture
                                ? 'Hafta $weekNumber - $date (Yaklaşan)'
                                : 'Hafta $weekNumber - $date',
                            style: TextStyle(
                              color: isFuture ? Colors.grey : null,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedWeek = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Stok / Depo",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalMaterials",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _materialsData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _materialsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_materialsData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _materialsData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_materialsData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _materialsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Keşif",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "${expeditionProvider.totalExpedition}",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _expeditionData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _expeditionData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_expeditionData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _expeditionData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_expeditionData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _expeditionData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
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
              Row(
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Montaj / Bakım",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalMaintenanceService",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _maintenanceData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _maintenanceData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_maintenanceData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _maintenanceData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_maintenanceData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _maintenanceData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.only(left: 10.0, right: 10),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Proje",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalProjects",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15.0, right: 20),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _projectsData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _projectsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_projectsData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _projectsData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_projectsData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _projectsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.description,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Teklif",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalOffers",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15.0, right: 20),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _offersData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _offersData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_offersData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _offersData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_offersData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _offersData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.task, color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Görev",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "${kanbanTakProvider.totalTasks}",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15.0, right: 20),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _tasksData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _tasksData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_tasksData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _tasksData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_tasksData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _tasksData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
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
              Column(
                children: [
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.4,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title: ChartTitle(
                              text: 'Proje Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Proje Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Proje Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.5,
                              dataSource: projectStateData,
                              xValueMapper: (ChartData name, _) => name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),
                  /*Expanded(
                    child: Container(
                        margin: EdgeInsets.all(10.0),
                        color: Colors.white,
                        child: SfCartesianChart(
                          title:
                          ChartTitle(text: 'Proje Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Proje Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(title: AxisTitle(text: 'Proje Sayısı'),),
                          series: [
                            BarSeries<ChartData, String>(
                              color: Colors.lightBlue,
                              width: 0.5,
                              dataSource: projectStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                            )
                          ],
                        )),
                  ),*/
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.4,
                      child: Card(
                          child: SfCircularChart(
                              title: ChartTitle(
                                  text: 'Görev Durumlarına Göre Dağılım'),
                              legend: Legend(
                                  isVisible: true,
                                  textStyle: TextStyle(fontSize: 8.0), position: LegendPosition.bottom),
                              series: <CircularSeries>[
                            // Render pie chart
                            DoughnutSeries<ChartData, String>(
                              animationDuration: 0,
                              radius:
                                  '50%', // Reduces the outer size of the chart
                              innerRadius:
                                  '60%', // Controls the thickness of the doughnut
                              dataSource: taskStateData,
                              pointColorMapper: (ChartData data, _) =>
                                  data.color,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                              // Explode all slices or specific ones
                              //explode: true, // To explode all slices
                              //explodeIndex: 3, // To explode a specific slice (Others in this case)
                              explodeOffset: '10%', // How far to explode

                              // Data label settings
                              dataLabelMapper: (ChartData data, _) {
                                final total = taskStateData.fold(
                                    0.0, (sum, item) => sum + item.y);
                                final percent =
                                    (data.y / total * 100).toStringAsFixed(1);
                                return '${data.y} (${percent}%)';
                              },
                              dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                labelPosition: ChartDataLabelPosition.outside,
                                textStyle: TextStyle(fontSize: 11),
                              ),
                              enableTooltip: true,
                            )
                          ]))),
                ],
              ),
              Column(
                children: [
                  /*Expanded(
                    child: Container(
                        margin: EdgeInsets.all(10.0),
                        color: Colors.white,
                        child: SfCartesianChart(
                          title:
                          ChartTitle(text: 'Teklif Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Teklif Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Teklif Sayısı'),
                          ),
                          series: [
                            BarSeries<ChartData, String>(
                              color: Colors.lightBlue,
                              width: 0.5,
                              dataSource: offerStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                            )
                          ],
                        )),
                  ),*/
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.4,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title: ChartTitle(
                              text: 'Teklif Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Teklif Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Teklif Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.5,
                              dataSource: offerStateData,
                              xValueMapper: (ChartData name, _) => name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),
                  /*Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.4,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title:
                          ChartTitle(text: 'Çalışan Bazında Görev Dağılımı'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Çalışanlar'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Görev Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.5,
                              dataSource: taskListData,
                              xValueMapper: (ChartData name, _) =>
                              name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),*/
                ],
              ),
            ],
          ),
        ),
      ),
      tablet: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 20),
                    child: Text(
                      "Raporlar",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 32,
                          color: Colors.white),
                    ),
                  ),
                  Container(
                    width: 240,
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                    margin: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(color: Colors.white),
                    child: DropdownButtonFormField(
                      dropdownColor: Colors.white,
                      iconDisabledColor: Colors.black,
                      iconEnabledColor: Colors.black,
                      isDense: true,
                      isExpanded: true,
                      hint: Text("Hafta Seç"),
                      value: _selectedWeek,
                      items: weekDates.map((date) {
                        if (date == "All Weeks") {
                          return DropdownMenuItem<String>(
                            value: date,
                            child: Text('Tüm Haftalar'),
                          );
                        }

                        final weekNumber = weekDates.indexOf(date);
                        final isFuture =
                            _parseDate(date)!.isAfter(DateTime.now());

                        return DropdownMenuItem<String>(
                          value: date,
                          enabled: !isFuture,
                          child: Text(
                            isFuture
                                ? 'Hafta $weekNumber - $date (Yaklaşan)'
                                : 'Hafta $weekNumber - $date',
                            style: TextStyle(
                              color: isFuture ? Colors.grey : null,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedWeek = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Stok / Depo",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalMaterials",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _materialsData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _materialsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_materialsData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _materialsData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_materialsData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _materialsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Keşif",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "${expeditionProvider.totalExpedition}",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _expeditionData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _expeditionData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_expeditionData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _expeditionData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_expeditionData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _expeditionData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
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
              Row(
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Montaj / Bakım",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalMaintenanceService",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _maintenanceData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _maintenanceData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_maintenanceData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _maintenanceData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_maintenanceData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _maintenanceData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.only(left: 10.0, right: 10),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.all_inbox,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Proje",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalProjects",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15.0, right: 20),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _projectsData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _projectsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_projectsData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _projectsData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_projectsData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _projectsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.description,
                                      color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Teklif",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "$totalOffers",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15.0, right: 20),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _offersData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _offersData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_offersData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _offersData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_offersData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _offersData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      margin: EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4.0),
                                  decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(Icons.task, color: Colors.white),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    "Toplam Görev",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, top: 5.0),
                                  child: Text(
                                    "${kanbanTakProvider.totalTasks}",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15.0, right: 20),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _tasksData.isIncrease
                                            ? Icons.add
                                            : Icons.remove,
                                        color: _tasksData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        size: 16,
                                      ),
                                      Text(
                                        "${_tasksData.percentageChange.abs().toStringAsFixed(0)}%",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _tasksData.isIncrease
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Image.asset(
                                        "assets/${_tasksData.isIncrease ? 'increase' : 'decrease'}.png",
                                        color: _tasksData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        width: 20,
                                        height: 20,
                                      )
                                    ],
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
              Column(
                children: [
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title: ChartTitle(
                              text: 'Proje Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Proje Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Proje Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.3,
                              dataSource: projectStateData,
                              xValueMapper: (ChartData name, _) => name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),
                  /*Expanded(
                    child: Container(
                        margin: EdgeInsets.all(10.0),
                        color: Colors.white,
                        child: SfCartesianChart(
                          title:
                          ChartTitle(text: 'Proje Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Proje Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(title: AxisTitle(text: 'Proje Sayısı'),),
                          series: [
                            BarSeries<ChartData, String>(
                              color: Colors.lightBlue,
                              width: 0.5,
                              dataSource: projectStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                            )
                          ],
                        )),
                  ),*/
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Card(
                          child: SfCircularChart(
                              title: ChartTitle(
                                  text: 'Görev Durumlarına Göre Dağılım'),
                              legend: Legend(
                                  isVisible: true,
                                  textStyle: TextStyle(fontSize: 8.0)),
                              series: <CircularSeries>[
                            // Render pie chart
                            DoughnutSeries<ChartData, String>(
                              animationDuration: 0,
                              radius:
                                  '70%', // Reduces the outer size of the chart
                              innerRadius:
                                  '70%', // Controls the thickness of the doughnut
                              dataSource: taskStateData,
                              pointColorMapper: (ChartData data, _) =>
                                  data.color,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                              // Explode all slices or specific ones
                              //explode: true, // To explode all slices
                              //explodeIndex: 3, // To explode a specific slice (Others in this case)
                              explodeOffset: '10%', // How far to explode

                              // Data label settings
                              dataLabelMapper: (ChartData data, _) {
                                final total = taskStateData.fold(
                                    0.0, (sum, item) => sum + item.y);
                                final percent =
                                    (data.y / total * 100).toStringAsFixed(1);
                                return '${data.y} (${percent}%)';
                              },
                              dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                labelPosition: ChartDataLabelPosition.outside,
                                textStyle: TextStyle(fontSize: 11),
                              ),
                              enableTooltip: true,
                            )
                          ]))),
                ],
              ),
              Column(
                children: [
                  /*Expanded(
                    child: Container(
                        margin: EdgeInsets.all(10.0),
                        color: Colors.white,
                        child: SfCartesianChart(
                          title:
                          ChartTitle(text: 'Teklif Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Teklif Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Teklif Sayısı'),
                          ),
                          series: [
                            BarSeries<ChartData, String>(
                              color: Colors.lightBlue,
                              width: 0.5,
                              dataSource: offerStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                            )
                          ],
                        )),
                  ),*/
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title: ChartTitle(
                              text: 'Teklif Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Teklif Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Teklif Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.3,
                              dataSource: offerStateData,
                              xValueMapper: (ChartData name, _) => name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),
                  /*Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title:
                          ChartTitle(text: 'Çalışan Bazında Görev Dağılımı'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Çalışanlar'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Görev Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.3,
                              dataSource: taskListData,
                              xValueMapper: (ChartData name, _) =>
                              name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),*/
                ],
              ),
            ],
          ),
        ),
      ),
      desktop: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 20),
                    child: Text(
                      "Raporlar",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 32,
                          color: Colors.white),
                    ),
                  ),
                  Container(
                    width: 240,
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                    margin: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(color: Colors.white),
                    child: DropdownButtonFormField(
                      dropdownColor: Colors.white,
                      iconDisabledColor: Colors.black,
                      iconEnabledColor: Colors.black,
                      isDense: true,
                      isExpanded: true,
                      hint: Text("Hafta Seç"),
                      value: _selectedWeek,
                      items: weekDates.map((date) {
                        if (date == "All Weeks") {
                          return DropdownMenuItem<String>(
                            value: date,
                            child: Text('Tüm Haftalar'),
                          );
                        }

                        final weekNumber = weekDates.indexOf(date);
                        final isFuture =
                            _parseDate(date)!.isAfter(DateTime.now());

                        return DropdownMenuItem<String>(
                          value: date,
                          enabled: !isFuture,
                          child: Text(
                            isFuture
                                ? 'Hafta $weekNumber - $date (Yaklaşan)'
                                : 'Hafta $weekNumber - $date',
                            style: TextStyle(
                              color: isFuture ? Colors.grey : null,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedWeek = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * 0.19,
                    color: Colors.white,
                    margin: EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20)),
                                child:
                                    Icon(Icons.all_inbox, color: Colors.white),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  "Toplam Stok / Depo",
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, top: 5.0),
                                child: Text(
                                  "$totalMaterials",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      _materialsData.isIncrease
                                          ? Icons.add
                                          : Icons.remove,
                                      color: _materialsData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text(
                                      "${_materialsData.percentageChange.abs().toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _materialsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Image.asset(
                                      "assets/${_materialsData.isIncrease ? 'increase' : 'decrease'}.png",
                                      color: _materialsData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      width: 20,
                                      height: 20,
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.19,
                    color: Colors.white,
                    margin: EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20)),
                                child:
                                    Icon(Icons.all_inbox, color: Colors.white),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  "Toplam Keşif",
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, top: 5.0),
                                child: Text(
                                  "${expeditionProvider.totalExpedition}",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      _expeditionData.isIncrease
                                          ? Icons.add
                                          : Icons.remove,
                                      color: _expeditionData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text(
                                      "${_expeditionData.percentageChange.abs().toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _expeditionData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Image.asset(
                                      "assets/${_expeditionData.isIncrease ? 'increase' : 'decrease'}.png",
                                      color: _expeditionData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      width: 20,
                                      height: 20,
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.19,
                    color: Colors.white,
                    margin: EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20)),
                                child:
                                    Icon(Icons.all_inbox, color: Colors.white),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  "Toplam Montaj / Bakım",
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, top: 5.0),
                                child: Text(
                                  "$totalMaintenanceService",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      _maintenanceData.isIncrease
                                          ? Icons.add
                                          : Icons.remove,
                                      color: _maintenanceData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text(
                                      "${_maintenanceData.percentageChange.abs().toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _maintenanceData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Image.asset(
                                      "assets/${_maintenanceData.isIncrease ? 'increase' : 'decrease'}.png",
                                      color: _maintenanceData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      width: 20,
                                      height: 20,
                                    )
                                  ],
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * 0.19,
                    color: Colors.white,
                    margin: EdgeInsets.only(left: 10.0, right: 10),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20)),
                                child:
                                    Icon(Icons.all_inbox, color: Colors.white),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  "Toplam Proje",
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, top: 5.0),
                                child: Text(
                                  "$totalProjects",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 15.0, right: 20),
                                child: Row(
                                  children: [
                                    Icon(
                                      _projectsData.isIncrease
                                          ? Icons.add
                                          : Icons.remove,
                                      color: _projectsData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text(
                                      "${_projectsData.percentageChange.abs().toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: _projectsData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Image.asset(
                                      "assets/${_projectsData.isIncrease ? 'increase' : 'decrease'}.png",
                                      color: _projectsData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      width: 20,
                                      height: 20,
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.19,
                    color: Colors.white,
                    margin: EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Icon(Icons.description,
                                    color: Colors.white),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  "Toplam Teklif",
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, top: 5.0),
                                child: Text(
                                  "$totalOffers",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 15.0, right: 20),
                                child: Row(
                                  children: [
                                    Icon(
                                      _offersData.isIncrease
                                          ? Icons.add
                                          : Icons.remove,
                                      color: _offersData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text(
                                      "${_offersData.percentageChange.abs().toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: _offersData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Image.asset(
                                      "assets/${_offersData.isIncrease ? 'increase' : 'decrease'}.png",
                                      color: _offersData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      width: 20,
                                      height: 20,
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.19,
                    color: Colors.white,
                    margin: EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Icon(Icons.task, color: Colors.white),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  "Toplam Görev",
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, top: 5.0),
                                child: Text(
                                  "${kanbanTakProvider.totalTasks}",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 15.0, right: 20),
                                child: Row(
                                  children: [
                                    Icon(
                                      _tasksData.isIncrease
                                          ? Icons.add
                                          : Icons.remove,
                                      color: _tasksData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text(
                                      "${_tasksData.percentageChange.abs().toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: _tasksData.isIncrease
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Image.asset(
                                      "assets/${_tasksData.isIncrease ? 'increase' : 'decrease'}.png",
                                      color: _tasksData.isIncrease
                                          ? Colors.green
                                          : Colors.red,
                                      width: 20,
                                      height: 20,
                                    )
                                  ],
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
              Column(
                children: [
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      color: Colors.white,
                      child: SfCartesianChart(
                        //isTransposed: true,
                        title: ChartTitle(
                            text: 'Proje Durumlarına Göre Dağılım'),
                        primaryXAxis: CategoryAxis(
                          title: AxisTitle(text: 'Proje Durumu'),
                          labelStyle: TextStyle(
                              fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                        primaryYAxis: NumericAxis(
                          title: AxisTitle(text: 'Proje Sayısı'),
                        ),
                        series: [
                          ColumnSeries<ChartData, String>(
                            width: 0.3,
                            dataSource: projectStateData,
                            xValueMapper: (ChartData name, _) => name.x,
                            yValueMapper: (ChartData val, _) => val.y,
                          )
                        ],
                      )),
                  /*Expanded(
                    child: Container(
                        margin: EdgeInsets.all(10.0),
                        color: Colors.white,
                        child: SfCartesianChart(
                          title:
                          ChartTitle(text: 'Proje Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Proje Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(title: AxisTitle(text: 'Proje Sayısı'),),
                          series: [
                            BarSeries<ChartData, String>(
                              color: Colors.lightBlue,
                              width: 0.5,
                              dataSource: projectStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                            )
                          ],
                        )),
                  ),*/
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      color: Colors.white,
                      child: SfCircularChart(
                          title: ChartTitle(
                              text: 'Görev Durumlarına Göre Dağılım'),
                          legend: Legend(
                              isVisible: true,
                              textStyle: TextStyle(fontSize: 8.0), position: LegendPosition.bottom),
                          series: <CircularSeries>[
                        // Render pie chart
                        DoughnutSeries<ChartData, String>(
                          animationDuration: 0,
                          //radius: '70%', // Reduces the outer size of the chart
                          innerRadius: '65%', // Controls the thickness of the doughnut
                          dataSource: taskStateData,
                          pointColorMapper: (ChartData data, _) =>
                              data.color,
                          xValueMapper: (ChartData data, _) => data.x,
                          yValueMapper: (ChartData data, _) => data.y,
                          // Explode all slices or specific ones
                          //explode: true, // To explode all slices
                          //explodeIndex: 3, // To explode a specific slice (Others in this case)
                          explodeOffset: '10%', // How far to explode

                          // Data label settings
                          dataLabelMapper: (ChartData data, _) {
                            final total = taskStateData.fold(
                                0.0, (sum, item) => sum + item.y);
                            final percent =
                                (data.y / total * 100).toStringAsFixed(1);
                            return '${data.y} (${percent}%)';
                          },
                          dataLabelSettings: DataLabelSettings(
                            isVisible: true,
                            labelPosition: ChartDataLabelPosition.outside,
                            textStyle: TextStyle(fontSize: 11),
                          ),
                          enableTooltip: true,
                        )
                      ])),
                ],
              ),
              Column(
                children: [
                  /*Expanded(
                    child: Container(
                        margin: EdgeInsets.all(10.0),
                        color: Colors.white,
                        child: SfCartesianChart(
                          title:
                          ChartTitle(text: 'Teklif Durumlarına Göre Dağılım'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Teklif Durumu'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Teklif Sayısı'),
                          ),
                          series: [
                            BarSeries<ChartData, String>(
                              color: Colors.lightBlue,
                              width: 0.5,
                              dataSource: offerStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                            )
                          ],
                        )),
                  ),*/
                  Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      color: Colors.white,
                      child: SfCartesianChart(
                        //isTransposed: true,
                        title: ChartTitle(
                            text: 'Teklif Durumlarına Göre Dağılım'),
                        primaryXAxis: CategoryAxis(
                          title: AxisTitle(text: 'Teklif Durumu'),
                          labelStyle: TextStyle(
                              fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                        primaryYAxis: NumericAxis(
                          title: AxisTitle(text: 'Teklif Sayısı'),
                        ),
                        series: [
                          ColumnSeries<ChartData, String>(
                            width: 0.3,
                            dataSource: offerStateData,
                            xValueMapper: (ChartData name, _) => name.x,
                            yValueMapper: (ChartData val, _) => val.y,
                          )
                        ],
                      )),
                  /*Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Card(
                        child: SfCartesianChart(
                          //isTransposed: true,
                          title:
                          ChartTitle(text: 'Çalışan Bazında Görev Dağılımı'),
                          primaryXAxis: CategoryAxis(
                            title: AxisTitle(text: 'Çalışanlar'),
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                          primaryYAxis: NumericAxis(
                            title: AxisTitle(text: 'Görev Sayısı'),
                          ),
                          series: [
                            ColumnSeries<ChartData, String>(
                              width: 0.3,
                              dataSource: taskListData,
                              xValueMapper: (ChartData name, _) =>
                              name.x,
                              yValueMapper: (ChartData val, _) => val.y,
                            )
                          ],
                        ),
                      )),*/
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<ChartData> _calculateProjectStateData(List<ProjectModel> projects) {
    final counts = {
      'Başlanmadı': 0,
      'Devam Ediyor': 0,
      'Tamamlandı': 0,
      'Askıda': 0,
      'İptal Edildi': 0,
      'Teslim Edildi': 0,
    };

    for (var project in projects) {
      final state = project.projectState ?? 'Unknown';
      counts[state] = (counts[state] ?? 0) + 1;
    }

    return counts.entries
        .map((e) => ChartData(e.key, e.value.toDouble()))
        .toList();
  }

  // Yeni metod: Kanban kolonlarından tüm görevleri al
  List<KanbanTask> _getAllTasksFromKanban(Map<String, KanbanColumn> columns) {
    List<KanbanTask> allTasks = [];

    for (var column in columns.values) {
      allTasks.addAll(column.tasks);
    }

    return allTasks;
  }

  List<ChartData> _calculateTaskStateData(List<KanbanTask> tasks) {
    final counts = {
      'PLANLAMA': 0,
      'TASARIM & MÜHENDİSLİK': 0,
      'KURULUM': 0,
      'TEST & ONAY': 0,
      'DEVREYE ALINDI': 0,
    };

    for (var task in tasks) {
      // Görevin bulunduğu kolonu kullan
      final column = task.column;

      // Eğer kolon map'te varsa sayacı artır
      if (counts.containsKey(column)) {
        counts[column] = (counts[column] ?? 0) + 1;
      } else {
        // Eğer beklenmeyen bir kolon adı gelirse, "Diğer" olarak ekleyebilirsiniz
        debugPrint('Beklenmeyen kolon adı: $column');
      }
    }

    return counts.entries
        .map((e) => ChartData(
              e.key,
              e.value.toDouble(),
              _getColumnColor(e.key),
            ))
        .toList();
  }

  Color _getColumnColor(String columnName) {
    switch (columnName) {
      case 'PLANLAMA':
        return Colors.blue;
      case 'TASARIM & MÜHENDİSLİK':
        return Colors.green;
      case 'KURULUM':
        return Colors.orange;
      case 'TEST & ONAY':
        return Colors.purple;
      case 'DEVREYE ALINDI':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  List<ChartData> _calculateOfferStateData(List<Offer> offers) {
    final counts = {
      'Onaylandı': 0,
      'Beklemede': 0,
      'Reddedildi': 0,
      'Görüşme Aşamasında': 0,
      'Revize Edildi': 0,
      'Hazırlanıyor': 0,
      'Arşivlendi': 0,
    };

    for (var offer in offers) {
      final state = offer.offerState ?? 'Unknown';
      counts[state] = (counts[state] ?? 0) + 1;
    }

    return counts.entries
        .map((e) => ChartData(e.key, e.value.toDouble()))
        .toList();
  }

  List<ChartData> calculateTaskByManagerData(List<TaskModel> taskList) {
    Map<String, int> taskCountByManager = {};

    for (var task in taskList) {
      String managerName = '${task.firstName} ${task.lastName}';
      taskCountByManager.update(managerName, (value) => value + 1,
          ifAbsent: () => 1);
    }

    return taskCountByManager.entries
        .map((entry) => ChartData(entry.key, entry.value.toDouble()))
        .toList();
  }
}

class WeekRange {
  final DateTime start; // Pazar günü (önceki haftanın son günü)
  final DateTime end; // Pazartesi günü (seçilen haftanın ilk günü)
  final bool hasRecords; // Bu aralıkta kayıt var mı?

  WeekRange(this.start, this.end, {this.hasRecords = false});

  DateTime? _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateFormat('dd/MM/yyyy').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  factory WeekRange.fromMonday(DateTime monday, List<dynamic> allRecords) {
    final pazar = monday.subtract(const Duration(days: 1));
    bool hasAnyRecords = false;

    // Kayıt kontrolü
    for (var record in allRecords) {
      final date = _getRecordDate(record);
      if (date != null &&
          (date.isAfter(pazar) || date.isAtSameMomentAs(pazar)) &&
          (date.isBefore(monday) || date.isAtSameMomentAs(monday))) {
        hasAnyRecords = true;
        break;
      }
    }

    return WeekRange(pazar, monday, hasRecords: hasAnyRecords);
  }

  static DateTime? _getRecordDate(dynamic record) {
    DateTime? _parseDate(String? dateString) {
      if (dateString == null || dateString.isEmpty) return null;
      try {
        return DateFormat('dd/MM/yyyy').parse(dateString);
      } catch (e) {
        return null;
      }
    }

    if (record is ProjectModel) return _parseDate(record.constructionDate);
    if (record is Offer) return _parseDate(record.offerDate);
    if (record is TaskModel) return _parseDate(record.date);
    if (record is MaterialStock) return _parseDate(record.date);
    if (record is MaintenanceService) {
      return _parseDate(record.date) ?? _parseDate(record.createdAt);
    }
    if (record is Meeting) return _parseDate(record.eventID);
    return null;
  }

  bool contains(DateTime? date) {
    if (date == null) return false;
    return (date.isAfter(start) || date.isAtSameMomentAs(start)) &&
        (date.isBefore(end) || date.isAtSameMomentAs(end));
  }

  @override
  String toString() {
    return '${DateFormat('dd/MM/yyyy').format(start)} - ${DateFormat('dd/MM/yyyy').format(end)}';
  }
}
