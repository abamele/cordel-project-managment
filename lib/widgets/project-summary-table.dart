import 'dart:async';
import 'package:flutter/material.dart';

class ProjectSummaryTable extends StatefulWidget {
  @override
  _ProjectSummaryTableState createState() => _ProjectSummaryTableState();
}

class _ProjectSummaryTableState extends State<ProjectSummaryTable> {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(10),
            child: const Text(
              'SON AKTİVİTELER / GÜNCELLEMELER ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              DropdownButton(
                  hint: Text("Filter by", style: TextStyle(color: Colors.black),),
                  value: 'Test',
                  items: [],
                  onChanged: (value) {
                    setState(() {
                      //selectedCategoryName = value;
                    });
                  }),
              SizedBox(
                width: 20.0,
              ),
              DropdownButton(
                  hint: Text("Order by", style: TextStyle(color: Colors.black)),
                  items: [
                    DropdownMenuItem(
                      value: "Date",
                      child: Text("Date"),
                    ),
                    DropdownMenuItem(
                      value: "Comments",
                      child: Text("Comments"),
                    ),
                    DropdownMenuItem(
                      value: "Views",
                      child: Text("Views"),
                    ),
                  ],
                  onChanged: (value) {}),
            ],
          ),
          SizedBox(height: 20,),
          Container(
            width: double.infinity,
            child: SingleChildScrollView(
              child: DataTable(
                columns: _createColumns(),
                rows: List.generate(5,
                        (index) {
                      //var data = filteredDataList[index];
                      return DataRow(
                        cells: [
                          DataCell(Text("${index}")),
                          DataCell(Text("18.04.2025	", style: TextStyle(fontSize: 12))),
                          DataCell(Text("10:15 ", style: TextStyle(fontSize: 12))),
                          DataCell(Text("Kurulum", style: TextStyle(fontSize: 12))),
                          DataCell(Text("Panel kurulumu tamamlandı", style: TextStyle(fontSize: 12))),
                          DataCell(Text("Ankara Projesi", style: TextStyle(fontSize: 12))),
                          DataCell(MaterialButton(
                            color: Colors.green,
                            child: Text("Düzenle", style: TextStyle(color: Colors.white)),
                            onPressed: () {},
                          )),
                          DataCell(MaterialButton(
                            color:  Colors.red,
                            child: Text("Sil", style: TextStyle(color: Colors.white)),
                            onPressed: () {},
                          )),
                        ],
                      );
                    }),
                dividerThickness: 1,
                dataRowHeight: 60,
                headingRowHeight: 60,
                showBottomBorder: true,
                headingTextStyle:
                TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                headingRowColor:
                MaterialStateProperty.resolveWith((states) => Color(0xff161f46)),
              ),
            ),
          ),

        ],
      ),
    );
  }

  List<DataColumn> _createColumns() {
    return [
      DataColumn(label: Text('Proje\nID/No', style: TextStyle(fontSize: 11.0),)),
      DataColumn(label: Text('Tarih', style: TextStyle(fontSize: 11.0))),
      DataColumn(label: Text('Saat', style: TextStyle(fontSize: 11.0))),
      DataColumn(label: Text('Tür', style: TextStyle(fontSize: 11.0))),
      DataColumn(label: Text('Açıklama', style: TextStyle(fontSize: 11.0))),
      DataColumn(label: Text('İlgili Kişi / Proje', style: TextStyle(fontSize: 11.0))),
      DataColumn(label: Text('#', style: TextStyle(fontSize: 11.0))),
      DataColumn(label: Text('#', style: TextStyle(fontSize: 11.0))),
    ];
  }

}