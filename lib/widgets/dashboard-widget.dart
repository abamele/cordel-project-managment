import 'dart:async';

import 'package:cordelprojectmanagement/providers/activity-provider.dart';
import 'package:cordelprojectmanagement/providers/kanban-task-provider.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:cordelprojectmanagement/widgets/activity-card-details.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../models/chart-data.dart';
import '../models/kanban-column.dart';
import '../models/kanban-task.dart';
import '../providers/material-stock-provider.dart';
import '../providers/offer-provider.dart';
import '../providers/project-list-provider.dart';
import '../providers/project-provider.dart';

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({super.key});

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  List<String> _selectedRowKeys = [];
  late String _sortColumnName;
  late bool _sortAscending;
  List<String>? _filterTexts;
  bool _willSearch = true;
  int? _latestTick;
  Timer? _timer;
  int _rowsPerPage = 10;
  String _searchText = '';

  List<int> _availableRowsPerPage = [
    5,
    10,
    20,
    50
  ]; // Define the available rows per page options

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

  @override
  Widget build(BuildContext context) {
    ProjectProvider projectProvider = Provider.of(context);
    projectProvider.getProjectData();
    projectProvider.getTopProjects();
    OfferProvider offerProvider = Provider.of(context);
    offerProvider.getOfferData();
    KanbanTakProvider kanbanTakProvider = Provider.of(context);
    kanbanTakProvider.fetchKanbanData();

    ActivityProvider activityProvider=Provider.of(context);

    MaterialStockProvider materialStockProvider = Provider.of(context);
    materialStockProvider.getMaterialStockData();

    // DÜZELTME: KanbanTakProvider'dan tüm görevleri al
    final allTasks = _getAllTasksFromKanban(kanbanTakProvider.columns);
    final taskStateData = _calculateTaskStateData(allTasks);

    // Filter projects based on search text
    final filteredProjects = _searchText.isEmpty
        ? projectProvider.topProjects
        : projectProvider.topProjects.where((project) {
      final projectName = project.projectName.toLowerCase() ?? '';
      final customerName = project.customerName.toLowerCase() ?? '';
      final projectState = project.projectState.toLowerCase() ?? '';
      final searchLower = _searchText.toLowerCase();

      return projectName.contains(searchLower) ||
          customerName.contains(searchLower) ||
          projectState.contains(searchLower);
    }).toList();

    return Responsive(
      mobile: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              //color: Color(0xffb6dddd),
              child: ActivityDetailsCard(),
              //height: MediaQuery.of(context).size.height * 1.1,
              width: double.infinity,
              /*decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/background_image.png"),
                  fit: BoxFit
                      .fill, // Ensure the image covers the entire container
                ),
              ),*/
            ),
            Container(
              margin: EdgeInsets.all(10.0),
              color: Colors.white,
              child: SizedBox(
                //height: 300, // Adjust based on layout
                width: double.infinity,
                child: SfCartesianChart(
                  title: ChartTitle(text: 'Genel Durum Özeti'),
                  primaryXAxis: CategoryAxis(
                    title: AxisTitle(text: 'Kategoriler'),
                    labelStyle: TextStyle(fontSize: 8, fontWeight: FontWeight.w500),
                    labelRotation: 45, // Rotate labels for better fit
                    labelIntersectAction: AxisLabelIntersectAction.rotate45,
                    interval: 1, // Show every label
                  ),
                  primaryYAxis: NumericAxis(
                    title: AxisTitle(text: 'Durum Sayısı'),
                    labelStyle: TextStyle(fontSize: 8),
                  ),
                  series: [
                    ColumnSeries<ChartData, String>(
                      animationDelay: 0,
                      animationDuration: 0,
                      width: 0.3,
                      dataSource: getDashboardData(
                        projectProvider,
                        offerProvider,
                        kanbanTakProvider,
                        materialStockProvider,
                      ),
                      xValueMapper: (ChartData data, _) => data.x,
                      yValueMapper: (ChartData data, _) => data.y,
                      dataLabelSettings: DataLabelSettings(
                        isVisible: true,
                        textStyle: TextStyle(fontSize: 8),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Container(
                margin: EdgeInsets.all(10.0),
                color: Colors.white,
                child: SfCircularChart(
                    title: ChartTitle(text: 'Görev Durumlarına Göre Dağılım'),
                    legend: Legend(isVisible: true, textStyle: TextStyle(fontSize: 8), position: LegendPosition.bottom),
                    series: <CircularSeries>[
                      // Render pie chart
                      DoughnutSeries<ChartData, String>(
                        animationDuration: 0,
                        radius: '50%', // Reduces the outer size of the chart
                        innerRadius: '60%', // Controls the thickness of the doughnut
                        dataSource: taskStateData,
                        pointColorMapper: (ChartData data, _) => data.color,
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
                          textStyle: TextStyle(fontSize: 8),
                        ),
                        enableTooltip: true,
                      )
                    ])),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: WebDataTable(
                header: Text(
                  'TOP 10 PROJELER ',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                /*actions: [
                  Container(
                    width: 150,
                    child: TextField(
                      decoration: InputDecoration(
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
                ],*/
                source: WebDataTableSource(
                  sortColumnName: _sortColumnName,
                  sortAscending: _sortAscending,
                  filterTexts: _filterTexts,
                  columns: [
                    WebDataColumn(
                      name: 'proje',
                      label: const Text('Proje Adı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'musteri',
                      label: const Text('Müşter Adı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'tarih',
                      label: const Text('Başlangiç Tarihi',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'durum',
                      label: const Text('Durum',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'aciklama',
                      label: const Text('AÇIKLAMA',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    /*WebDataColumn(
                      name: 'ilgiliKisi',
                      label: const Text('İLGİLİ KİŞİ/PROJE', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                      sortable: false,
                    ),*/
                    /*WebDataColumn(
                      name: 'Güncelle',
                      label: const Text(
                        'Güncelle',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            FontAwesomeIcons.edit,
                            size: 12,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            //_showUpdateDialog(context, value);
                          },
                        ),
                      ),
                    ),*/
                    /*WebDataColumn(
                      name: 'Sil',
                      label: const Text(
                        'Sil',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            CupertinoIcons.delete,
                            color: Colors.red,
                            size: 12,
                          ),
                          onPressed: () async {},
                        ),
                      ),
                    ),*/
                  ],
                  rows: filteredProjects.map((project) {
                    return {
                      'id': project.projectCode ?? '', // Unique identifier
                      'proje': project.projectName ?? '',
                      'musteri': project.customerName ?? '',
                      'tarih': project.constructionDate ?? '',
                      'durum': project.projectState ?? '',
                      'aciklama': project.notes ?? '',
                      //'Güncelle': project.projectCode ?? '', // Used for the action button
                      //'Sil': project.projectCode ?? '', // Used for the action button
                    };
                  }).toList(),
                  /*onTapRow: (rows, index) {
                    print('onTapRow(): index = $index, row = ${rows[index]}');
                  },*/
                  primaryKeyName: 'id',
                ),
                //horizontalMargin: 100,
                /*onPageChanged: (offset) {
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
                availableRowsPerPage:
                    _availableRowsPerPage,*/ // Set the available rows per page options
              ),
            ),
          ],
        ),
      ),
      tablet: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              //color: Color(0xffb6dddd),
              child: ActivityDetailsCard(),
              //height: MediaQuery.of(context).size.height * 0.9,
              //width: double.infinity,
              /*decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/background_image.png"),
                  fit: BoxFit
                      .fill, // Ensure the image covers the entire container
                ),
              ),*/
            ),
            Container(
                margin: EdgeInsets.all(15.0),
                child: Card(
                  child: SfCartesianChart(
                    //isTransposed: true,
                    title:
                    ChartTitle(text: 'Genel Durum Özeti'),
                    primaryXAxis: CategoryAxis(
                      title: AxisTitle(text: 'Kategoriler'),
                      labelStyle: TextStyle(
                          fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                    primaryYAxis: NumericAxis(
                      title: AxisTitle(text: 'Durum Sayısı'),
                    ),
                    series: [
                      ColumnSeries<ChartData, String>(
                        width: 0.3,
                        dataSource: getDashboardData(
                          projectProvider,
                          offerProvider,
                          kanbanTakProvider,
                          materialStockProvider,
                        ),
                        xValueMapper: (ChartData name, _) =>
                        name.x,
                        yValueMapper: (ChartData val, _) => val.y,
                      )
                    ],
                  ),
                )),
            Container(
                margin: EdgeInsets.all(15.0),
                child: Card(
                    child: SfCircularChart(
                        title: ChartTitle(text: 'Görev Durumlarına Göre Dağılım'),
                        legend: Legend(isVisible: true),
                        series: <CircularSeries>[
                          // Render pie chart
                          DoughnutSeries<ChartData, String>(
                            animationDuration: 0,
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
                              textStyle: TextStyle(fontSize: 14),
                            ),
                            enableTooltip: true,
                          )
                        ]))),
            Container(
              padding: const EdgeInsets.all(8.0),
              width: double.infinity,
              child: WebDataTable(
                header: Text(
                  'TOP 10 PROJELER ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                /*actions: [
                  Container(
                    width: 300,
                    child: TextField(
                      decoration: InputDecoration(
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
                ],*/
                source: WebDataTableSource(
                  sortColumnName: _sortColumnName,
                  sortAscending: _sortAscending,
                  filterTexts: _filterTexts,
                  columns: [
                    WebDataColumn(
                      name: 'proje',
                      label: const Text('Proje Adı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'musteri',
                      label: const Text('Müşter Adı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'tarih',
                      label: const Text('Başlangiç Tarihi',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'durum',
                      label: const Text('Durum',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'aciklama',
                      label: const Text('AÇIKLAMA',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 8)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    /*WebDataColumn(
                      name: 'ilgiliKisi',
                      label: const Text('İLGİLİ KİŞİ/PROJE', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                      sortable: false,
                    ),*/
                    /*WebDataColumn(
                      name: 'Güncelle',
                      label: const Text(
                        'Güncelle',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            FontAwesomeIcons.edit,
                            size: 12,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            //_showUpdateDialog(context, value);
                          },
                        ),
                      ),
                    ),*/
                    /*WebDataColumn(
                      name: 'Sil',
                      label: const Text(
                        'Sil',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            CupertinoIcons.delete,
                            color: Colors.red,
                            size: 12,
                          ),
                          onPressed: () async {},
                        ),
                      ),
                    ),*/
                  ],
                  rows: filteredProjects.map((project) {
                    return {
                      'id': project.projectCode ?? '', // Unique identifier
                      'proje': project.projectName ?? '',
                      'musteri': project.customerName ?? '',
                      'tarih': project.constructionDate ?? '',
                      'durum': project.projectState ?? '',
                      'aciklama': project.notes ?? '',
                      //'Güncelle': project.projectCode ?? '', // Used for the action button
                      //'Sil': project.projectCode ?? '', // Used for the action button
                    };
                  }).toList(),
                  /*onTapRow: (rows, index) {
                    print('onTapRow(): index = $index, row = ${rows[index]}');
                  },*/
                  primaryKeyName: 'id',
                ),
                horizontalMargin: 100,
                /*onPageChanged: (offset) {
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
                availableRowsPerPage:
                    _availableRowsPerPage,*/ // Set the available rows per page options
              ),
            ),
          ],
        ),
      ),
      desktop: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              //color: Color(0xffb6dddd),
              child: ActivityDetailsCard(),
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/background_image.png"),
                  fit: BoxFit
                      .fill, // Ensure the image covers the entire container
                ),
              ),
            ),
            SizedBox(height: 18),
            SizedBox(
                child: Row(
              children: [
                Expanded(
                  child: Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.5,
                      color: Colors.white,
                      child: SfCartesianChart(
                        //isTransposed: true,
                        title:
                        ChartTitle(text: 'Genel Durum Özeti'),
                        primaryXAxis: CategoryAxis(
                          title: AxisTitle(text: 'Kategoriler'),
                          labelStyle: TextStyle(
                              fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                        primaryYAxis: NumericAxis(
                          title: AxisTitle(text: 'Durum Sayısı'),
                        ),
                        series: [
                          ColumnSeries<ChartData, String>(
                            width: 0.3,
                            dataSource: getDashboardData(
                              projectProvider,
                              offerProvider,
                              kanbanTakProvider,
                              materialStockProvider,
                            ),
                            xValueMapper: (ChartData name, _) =>
                                name.x,
                            yValueMapper: (ChartData val, _) => val.y,
                          )
                        ],
                      )),
                ),
                Expanded(
                  child: Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: SfPyramidChart(
                          legend: Legend(isVisible: true, position: LegendPosition.bottom, textStyle: TextStyle(fontSize: 8.0, color: Colors.white)),
                          series:PyramidSeries<ChartData, String>(
                            animationDuration: 0,
                              dataSource: taskStateData,
                              xValueMapper: (ChartData data, _) => data.x,
                              yValueMapper: (ChartData data, _) => data.y,
                              // Render the data label
                              dataLabelSettings:DataLabelSettings(isVisible : true),
                            // Data label settings
                            textFieldMapper: (ChartData data, _) {
                              final total = taskStateData.fold(
                                  0.0, (sum, item) => sum + item.y);
                              final percent =
                              (data.y / total * 100).toStringAsFixed(1);
                              return '${percent}%';
                            },

                          ),
                      )
                  ),
                ),
                /*Expanded(
                  child: Container(
                      margin: EdgeInsets.all(15.0),
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: Card(
                          child: SfCircularChart(
                              title: ChartTitle(text: 'Görev Durumlarına Göre Dağılım'),
                              legend: Legend(isVisible: true, textStyle: TextStyle(fontSize: 8.0), position: LegendPosition.bottom),
                              series: <CircularSeries>[
                            // Render pie chart
                            DoughnutSeries<ChartData, String>(
                              animationDuration: 0,
                              radius: '70%', // Reduces the outer size of the chart
                              innerRadius: '70%', // Controls the thickness of the doughnut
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
                ),*/
              ],
            )),
            Container(
              padding: const EdgeInsets.all(8.0),
              width: double.infinity,
              //height: MediaQuery.of(context).size.height * 0.6,
              child: WebDataTable(
                header: Text(
                  'TOP 10 PROJELER ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                /*actions: [
                  Container(
                    width: 300,
                    child: TextField(
                      decoration: InputDecoration(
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
                        setState(() {
                          _searchText = text;
                        });
                      },
                    ),
                  ),
                ],*/
                source: WebDataTableSource(
                  sortColumnName: _sortColumnName,
                  sortAscending: _sortAscending,
                  filterTexts: _filterTexts,
                  columns: [
                    WebDataColumn(
                      name: 'proje',
                      label: const Text('Proje Adı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'musteri',
                      label: const Text('Müşter Adı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'tarih',
                      label: const Text('Başlangiç Tarihi',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'durum',
                      label: const Text('Durum',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    WebDataColumn(
                      name: 'aciklama',
                      label: const Text('AÇIKLAMA',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11)),
                      dataCell: (value) => DataCell(Text('$value')),
                    ),
                    /*WebDataColumn(
                      name: 'ilgiliKisi',
                      label: const Text('İLGİLİ KİŞİ/PROJE', style: TextStyle(fontWeight: FontWeight.bold)),
                      dataCell: (value) => DataCell(Text('$value')),
                      sortable: false,
                    ),*/
                    /*WebDataColumn(
                      name: 'Güncelle',
                      label: const Text(
                        'Güncelle',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            FontAwesomeIcons.edit,
                            size: 12,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            //_showUpdateDialog(context, value);
                          },
                        ),
                      ),
                    ),*/
                    /*WebDataColumn(
                      name: 'Sil',
                      label: const Text(
                        'Sil',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      dataCell: (value) => DataCell(
                        IconButton(
                          icon: Icon(
                            CupertinoIcons.delete,
                            color: Colors.red,
                            size: 12,
                          ),
                          onPressed: () async {},
                        ),
                      ),
                    ),*/
                  ],
                  rows: filteredProjects.map((project) {
                    return {
                      'id': project.projectCode ?? '', // Unique identifier
                      'proje': project.projectName ?? '',
                      'musteri': project.customerName ?? '',
                      'tarih': project.constructionDate ?? '',
                      'durum': project.projectState ?? '',
                      'aciklama': project.notes ?? '',
                      //'Güncelle': project.projectCode ?? '', // Used for the action button
                      //'Sil': project.projectCode ?? '', // Used for the action button
                    };
                  }).toList(),
                  /*onTapRow: (rows, index) {
                    print('onTapRow(): index = $index, row = ${rows[index]}');
                  },*/

                  primaryKeyName: 'id',
                ),
                horizontalMargin: 100,
                /*onPageChanged: (offset) {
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
                availableRowsPerPage:
                    _availableRowsPerPage,*/ // Set the available rows per page options
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ChartData> getDashboardData(
      ProjectProvider projectProvider,
      OfferProvider offerProvider,
      KanbanTakProvider kanbanTaskProvider,
      MaterialStockProvider stockProvider,
      ) {
    return [
      ChartData('Aktif Projeler', projectProvider.activeProjectCount.toDouble()),
      ChartData('Bekleyen Teklifler', offerProvider.pendingOffersCount.toDouble()),
      ChartData('Bugünkü Görevler', kanbanTaskProvider.todayTaskCount.toDouble()),
      ChartData('Kritik Stok', stockProvider.criticalMaterialsCount.toDouble()),
      ChartData('Tamamlanan Projeler', projectProvider.completedProjectsCount.toDouble()),
    ];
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

}

class OfferModel {
  String? offerName;
  double value;

  OfferModel({this.offerName, required this.value});
}

