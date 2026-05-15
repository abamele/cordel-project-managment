import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:icons_flutter/icons_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/activity.dart';
import '../models/kanban-task.dart';
import '../providers/activity-provider.dart';
import '../providers/authNotifier-provider.dart';
import '../providers/kanban-task-provider.dart';
import '../providers/user-role-provider.dart';

class KanbanBoard extends StatefulWidget {
  @override
  _KanbanBoardState createState() => _KanbanBoardState();
}

class _KanbanBoardState extends State<KanbanBoard> {
  final Uuid _uuid = Uuid();
  String? _selectedDropdownState;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<KanbanTakProvider>(context, listen: false).fetchKanbanData();
    });
  }

  void _showAddTaskDialog(BuildContext context, String columnName) {
    final provider = Provider.of<KanbanTakProvider>(context, listen: false);
    final _formKey = GlobalKey<FormState>();

    // Controllers for each field
    final titleController = TextEditingController();
    final projectNameController = TextEditingController();
    final persAppointController = TextEditingController();
    final taskStartDateController = TextEditingController();
    final taskEndDateController = TextEditingController();
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(child: Text('Görev Ekle')),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Başlık",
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
                        width: MediaQuery.of(context).size.width * 0.5,
                        child: TextFormField(
                            controller: titleController,
                            decoration: InputDecoration(
                              hintText: 'Başlık giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen başlık giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Project Name Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Proje Adı",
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
                            controller: projectNameController,
                            decoration: InputDecoration(
                              hintText: 'Proje Adı giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen proje Adı giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Start Date Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Başlangıç Tarihi",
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
                          controller: taskStartDateController,
                          decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.calendar_month)),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('dd/MM/yyyy').format(pickedDate);
                              taskStartDateController.text = formattedDate;
                            }
                          },
                        ),
                      ),

                      // End Date Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Bitiş Tarihi",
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
                          controller: taskEndDateController,
                          decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.calendar_month)),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('dd/MM/yyyy').format(pickedDate);
                              taskEndDateController.text = formattedDate;
                            }
                          },
                        ),
                      ),

                      // Responsible Person Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Sorumlu Kişi",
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
                            controller: persAppointController,
                            decoration: InputDecoration(
                              hintText: 'Sorumlu Kişi giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen Sorumlu Kişi giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Comment Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0, right: 8.0),
                        child: Row(
                          children: [
                            Text("Açıklama",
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
                          maxLines: 4,
                          controller: commentController,
                          decoration: InputDecoration(
                            hintText: 'Açıklama giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    ActivityProvider _activityProvider =
                        Provider.of<ActivityProvider>(context, listen: false);
                    if (_formKey.currentState!.validate()) {
                      final newTask = KanbanTask(
                        id: _uuid.v4() ?? '',
                        taskTitle: titleController.text ?? '',
                        projectName: projectNameController.text ?? '',
                        persAppoint: persAppointController.text,
                        taskStartDate: taskStartDateController.text ?? '',
                        taskEndDate: taskEndDateController.text ?? '',
                        comment: commentController.text ?? '',
                        column: columnName ?? '',
                      );
                      // 2. AKTİVİTE OLUŞTUR ve EKLE
                      Activity activity = Activity(
                        id: _uuid.v4(),
                        type: 'create',
                        title: 'Yeni Görev Oluşturdu',
                        description: '${titleController.text} görevi eklendi' ?? '',
                        date: DateTime.now(),
                        user: Hive.box("userbox").get("name").toString() ?? '',
                        color: 'green',
                      );
                      await provider.addTask(columnName, newTask);
                      await _activityProvider.addActivity(activity);
                      Navigator.pop(context);
                    }
                  },
                  child: Text('Görev Ekle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddTaskDialogMobile(BuildContext context, String columnName) {
    final provider = Provider.of<KanbanTakProvider>(context, listen: false);
    final _formKey = GlobalKey<FormState>();

    // Controllers for each field
    final titleController = TextEditingController();
    final projectNameController = TextEditingController();
    final persAppointController = TextEditingController();
    final taskStartDateController = TextEditingController();
    final taskEndDateController = TextEditingController();
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(child: Text('Görev Ekle', style: TextStyle(fontSize: 16))),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Başlık",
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
                        width: MediaQuery.of(context).size.width,
                        child: TextFormField(
                            controller: titleController,
                            decoration: InputDecoration(
                              hintText: 'Başlık giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen başlık giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Project Name Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Proje Adı",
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
                            controller: projectNameController,
                            decoration: InputDecoration(
                              hintText: 'Proje Adı giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen proje Adı giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Start Date Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Başlangıç Tarihi",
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
                          controller: taskStartDateController,
                          decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.calendar_month)),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              String formattedDate =
                              DateFormat('dd/MM/yyyy').format(pickedDate);
                              taskStartDateController.text = formattedDate;
                            }
                          },
                        ),
                      ),

                      // End Date Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Bitiş Tarihi",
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
                          controller: taskEndDateController,
                          decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.calendar_month)),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              String formattedDate =
                              DateFormat('dd/MM/yyyy').format(pickedDate);
                              taskEndDateController.text = formattedDate;
                            }
                          },
                        ),
                      ),

                      // Responsible Person Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Sorumlu Kişi",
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
                            controller: persAppointController,
                            decoration: InputDecoration(
                              hintText: 'Sorumlu Kişi giriniz...',
                              hintStyle:
                              TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen Sorumlu Kişi giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Comment Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0, right: 8.0),
                        child: Row(
                          children: [
                            Text("Açıklama",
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
                          maxLines: 4,
                          controller: commentController,
                          decoration: InputDecoration(
                            hintText: 'Açıklama giriniz...',
                            hintStyle:
                            TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    ActivityProvider _activityProvider =
                    Provider.of<ActivityProvider>(context, listen: false);
                    if (_formKey.currentState!.validate()) {
                      final newTask = KanbanTask(
                        id: _uuid.v4() ?? '',
                        taskTitle: titleController.text ?? '',
                        projectName: projectNameController.text ?? '',
                        persAppoint: persAppointController.text,
                        taskStartDate: taskStartDateController.text ?? '',
                        taskEndDate: taskEndDateController.text ?? '',
                        comment: commentController.text ?? '',
                        column: columnName ?? '',
                      );
                      // 2. AKTİVİTE OLUŞTUR ve EKLE
                      Activity activity = Activity(
                        id: _uuid.v4(),
                        type: 'create',
                        title: 'Yeni Görev Oluşturdu',
                        description: '${titleController.text} görevi eklendi' ?? '',
                        date: DateTime.now(),
                        user: Hive.box("userbox").get("name").toString() ?? '',
                        color: 'green',
                      );
                      await provider.addTask(columnName, newTask);
                      await _activityProvider.addActivity(activity);
                      Navigator.pop(context);
                    }
                  },
                  child: Text('Görev Ekle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final kanbanProvider = Provider.of<KanbanTakProvider>(context);
    final columns = kanbanProvider.columnNames;
    final columnData = kanbanProvider.columns;

    final userProvider = Provider.of<UserRoleProvider>(context);
    final authNotifier = Provider.of<AuthNotifier>(context); // ADD THIS

    // Get the ACTUAL current user from AuthNotifier
    final currentUser =
        authNotifier.userDetails; // Use this instead of hardcoded ID

    // Set current user in offer provider
    if (currentUser != null) {
      kanbanProvider.setCurrentUser(currentUser);
    }
    // Check permissions
    final canView = kanbanProvider.canViewTask;
    final canCreate = kanbanProvider.canCreateTask;
    final canEdit = kanbanProvider.canEditTask;
    final canDelete = kanbanProvider.canDeleteTask;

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
          : SafeArea(
        child: Column(
          children: [
            // Header with "Add Task" button
            Container(
              margin: EdgeInsets.only(left: 10, right: 20, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Görevler",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white),
                    ),
                  ),
                  canCreate
                      ? InkWell(
                    child: Container(
                      padding: EdgeInsets.all(8.0),
                      margin: EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors
                              .green, // Outline border color
                          width: 2.0, // Outline border width
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.add,
                            color: Colors.green,
                            size: 12,
                          ),
                          Text("Görev Ekle",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.green)),
                        ],
                      ),
                    ),
                    onTap: () {
                      _showAddTaskDialogMobile(context, 'PLANLAMA');
                    },
                  )
                      : SizedBox.shrink(),
                ],
              ),
            ),
            // Kanban Board Columns
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: columns.map((col) {
                    final tasks = columnData[col]?.tasks ?? [];
                    return Container(
                      width: MediaQuery.of(context).size.width * 0.5,
                      height: MediaQuery.of(context).size.height * 0.8,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xff161f46),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Column Header
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              '$col (${tasks.length})',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                          ),
                          Divider(color: Colors.white54),
                          // Tasks List
                          Expanded(
                            child: DragTarget<KanbanTask>(
                              onAccept: (task) {
                                final fromColumn =
                                    kanbanProvider.draggedItemColumn;
                                if (fromColumn != null &&
                                    task != null) {
                                  kanbanProvider.moveTask(
                                      task, fromColumn, col);
                                }
                              },
                              builder: (context, candidateData,
                                  rejectedData) {
                                return ReorderableListView(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  onReorder: (oldIndex, newIndex) {
                                    kanbanProvider.reorderTask(
                                        col, oldIndex, newIndex);
                                  },
                                  children: [
                                    ...tasks.map((task) {
                                      final index = tasks.indexOf(task);
                                      return Draggable<KanbanTask>(
                                        key: ValueKey(
                                            '${task.id}-$col-$index'),
                                        data: task,
                                        feedback: Material(
                                          child: Container(
                                            width: 210,
                                            padding:
                                            const EdgeInsets.all(
                                                12.0),
                                            decoration: BoxDecoration(
                                              color: Color(0xFF334155),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  15),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.2),
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: _buildTaskCard(task),
                                          ),
                                        ),
                                        childWhenDragging: Container(),
                                        onDragStarted: () {
                                          kanbanProvider.setDraggedItem(
                                              task, col);
                                        },
                                        child: Card(
                                          key: ValueKey(
                                              '${task.id}-$col-$index'),
                                          color: Color(0xFF334155),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(
                                                8),
                                          ),
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6),
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.all(
                                                12.0),
                                            child: _buildTaskCard(task),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Add Task Button (only for PLANLAMA column)
                          if (col == 'PLANLAMA')
                            canCreate
                                ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextButton.icon(
                                onPressed: () =>
                                    _showAddTaskDialogMobile(
                                        context, col),
                                icon: Icon(Icons.add,
                                    color: Colors.white),
                                label: Text('Görev Ekle',
                                    style: TextStyle(
                                        color: Colors.white)),
                              ),
                            )
                                : SizedBox.shrink(),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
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
          : SafeArea(
        child: Column(
          children: [
            // Header with "Add Task" button
            Container(
              margin: EdgeInsets.only(left: 10, right: 20, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Görevler",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: Colors.white),
                    ),
                  ),
                  canCreate
                      ? MaterialButton(
                    color: Colors.white,
                    padding: EdgeInsets.all(15.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.add, color: Colors.black),
                        Text("Görev Ekle",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black)),
                      ],
                    ),
                    onPressed: () {
                      _showAddTaskDialog(context, 'PLANLAMA');
                    },
                  )
                      : SizedBox.shrink(),
                ],
              ),
            ),

            // Kanban Board Columns
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: columns.map((col) {
                    final tasks = columnData[col]?.tasks ?? [];
                    return Container(
                      width: MediaQuery.of(context).size.width * 0.3,
                      height: MediaQuery.of(context).size.height * 0.8,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xff161f46),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Column Header
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              '$col (${tasks.length})',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                          ),
                          Divider(color: Colors.white54),
                          // Tasks List
                          Expanded(
                            child: DragTarget<KanbanTask>(
                              onAccept: (task) {
                                final fromColumn =
                                    kanbanProvider.draggedItemColumn;
                                if (fromColumn != null &&
                                    task != null) {
                                  kanbanProvider.moveTask(
                                      task, fromColumn, col);
                                }
                              },
                              builder: (context, candidateData,
                                  rejectedData) {
                                return ReorderableListView(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  onReorder: (oldIndex, newIndex) {
                                    kanbanProvider.reorderTask(
                                        col, oldIndex, newIndex);
                                  },
                                  children: [
                                    ...tasks.map((task) {
                                      final index = tasks.indexOf(task);
                                      return Draggable<KanbanTask>(
                                        key: ValueKey(
                                            '${task.id}-$col-$index'),
                                        data: task,
                                        feedback: Material(
                                          child: Container(
                                            width: 210,
                                            padding:
                                            const EdgeInsets.all(
                                                12.0),
                                            decoration: BoxDecoration(
                                              color: Color(0xFF334155),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  15),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.2),
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: _buildTaskCard(task),
                                          ),
                                        ),
                                        childWhenDragging: Container(),
                                        onDragStarted: () {
                                          kanbanProvider.setDraggedItem(
                                              task, col);
                                        },
                                        child: Card(
                                          key: ValueKey(
                                              '${task.id}-$col-$index'),
                                          color: Color(0xFF334155),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(
                                                8),
                                          ),
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6),
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.all(
                                                12.0),
                                            child: _buildTaskCard(task),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Add Task Button (only for PLANLAMA column)
                          if (col == 'PLANLAMA')
                            canCreate
                                ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextButton.icon(
                                onPressed: () =>
                                    _showAddTaskDialog(
                                        context, col),
                                icon: Icon(Icons.add,
                                    color: Colors.white),
                                label: Text('Görev Ekle',
                                    style: TextStyle(
                                        color: Colors.white)),
                              ),
                            )
                                : SizedBox.shrink(),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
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
          : SafeArea(
        child: Column(
          children: [
            // Header with "Add Task" button
            Container(
              margin: EdgeInsets.only(left: 10, right: 20, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Görevler",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: Colors.white),
                    ),
                  ),
                  canCreate
                      ? MaterialButton(
                    color: Colors.white,
                    padding: EdgeInsets.all(15.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.add, color: Colors.black),
                        Text("Görev Ekle",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black)),
                      ],
                    ),
                    onPressed: () {
                      _showAddTaskDialog(context, 'PLANLAMA');
                    },
                  )
                      : SizedBox.shrink(),
                ],
              ),
            ),
            // Kanban Board Columns
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: columns.map((col) {
                    final tasks = columnData[col]?.tasks ?? [];
                    return Container(
                      width: MediaQuery.of(context).size.width * 0.15,
                      height: MediaQuery.of(context).size.height * 0.8,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xff161f46),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Column Header
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              '$col (${tasks.length})',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                          ),
                          Divider(color: Colors.white54),
                          // Tasks List
                          Expanded(
                            child: DragTarget<KanbanTask>(
                              onAccept: (task) {
                                final fromColumn =
                                    kanbanProvider.draggedItemColumn;
                                if (fromColumn != null &&
                                    task != null) {
                                  kanbanProvider.moveTask(
                                      task, fromColumn, col);
                                }
                              },
                              builder: (context, candidateData,
                                  rejectedData) {
                                return ReorderableListView(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  onReorder: (oldIndex, newIndex) {
                                    kanbanProvider.reorderTask(
                                        col, oldIndex, newIndex);
                                  },
                                  children: [
                                    ...tasks.map((task) {
                                      final index = tasks.indexOf(task);
                                      return Draggable<KanbanTask>(
                                        key: ValueKey(
                                            '${task.id}-$col-$index'),
                                        data: task,
                                        feedback: Container(
                                          width: 210,
                                          padding: const EdgeInsets.all(
                                              12.0),
                                          decoration: BoxDecoration(
                                            color: Color(0xFF334155),
                                            borderRadius:
                                            BorderRadius.circular(
                                                15),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.2),
                                                blurRadius: 4,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: _buildTaskCard(task),
                                        ),
                                        childWhenDragging: Container(),
                                        onDragStarted: () {
                                          kanbanProvider.setDraggedItem(
                                              task, col);
                                        },
                                        child: Card(
                                          key: ValueKey(
                                              '${task.id}-$col-$index'),
                                          color: Color(0xFF334155),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(
                                                8),
                                          ),
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6),
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.all(
                                                12.0),
                                            child: _buildTaskCard(task),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Add Task Button (only for PLANLAMA column)
                          if (col == 'PLANLAMA')
                            canCreate
                                ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextButton.icon(
                                onPressed: () =>
                                    _showAddTaskDialog(
                                        context, col),
                                icon: Icon(Icons.add,
                                    color: Colors.white),
                                label: Text('Görev Ekle',
                                    style: TextStyle(
                                        color: Colors.white)),
                              ),
                            )
                                : SizedBox.shrink(),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(KanbanTask task) {
    final kanbanProvider = Provider.of<KanbanTakProvider>(context);
    // Check permissions
    final canEdit = kanbanProvider.canEditTask;
    final canDelete = kanbanProvider.canDeleteTask;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Task Title
        Text(
          task.taskTitle,
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
        SizedBox(height: 8),

        // Project Name
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Proje: ",
              style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 12),
            ),
            Expanded(
              child: Text(
                task.projectName,
                style: TextStyle(color: Colors.white, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        // End Date
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bitiş: ",
                style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
            Expanded(
              child: Text(
                task.taskEndDate!,
                style: TextStyle(color: Colors.red[200], fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        // Responsible Person
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Sorumlu: ",
                style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
            Expanded(
              child: Text(
                task.persAppoint,
                style: TextStyle(color: Colors.white, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
                onPressed: () => _showTaskDetails(context, task),
                icon: Icon(
                  Icons.open_in_new,
                  color: Colors.blueGrey,
                )),
            canDelete? IconButton(
                onPressed: () =>
                    _confirmDeleteTask(context, task, task.taskTitle),
                icon: Icon(
                  CupertinoIcons.delete,
                  color: Colors.red,
                  size: 20,
                )): SizedBox.shrink(),
            canEdit? IconButton(
                onPressed: () => _showEditTaskDialog(context, task),
                icon: Icon(
                  FontAwesome.pencil_square_o,
                  color: Colors.amber,
                  size: 20,
                )): SizedBox.shrink(),
          ],
        )
      ],
    );
  }

  void _showTaskDetails(BuildContext context, KanbanTask task) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(child: Text('Görev Detayları')),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Başlık', task.taskTitle),
                _buildDetailRow('Proje Adı', task.projectName),
                _buildDetailRow('Başlangıç Tarihi', task.taskStartDate!),
                _buildDetailRow('Bitiş Tarihi', task.taskEndDate!),
                _buildDetailRow('Sorumlu Kişi', task.persAppoint),
                _buildDetailRow('Açıklama', task.comment),
                _buildDetailRow('Durum', task.column),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Kapat'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.3,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, KanbanTask task) {
    final provider = Provider.of<KanbanTakProvider>(context, listen: false);
    final _formKey = GlobalKey<FormState>();

    // Controllers for each field
    final titleController = TextEditingController(text: task.taskTitle);
    final projectNameController = TextEditingController(text: task.projectName);
    final persAppointController = TextEditingController(text: task.persAppoint);
    final taskStartDateController =
        TextEditingController(text: task.taskStartDate);
    final taskEndDateController = TextEditingController(text: task.taskEndDate);
    final commentController = TextEditingController(text: task.comment);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(child: Text('Görevi Düzenle')),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Başlık",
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
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: TextFormField(
                            controller: titleController,
                            decoration: InputDecoration(
                              //labelText: 'Başlık giriniz...',
                              hintText: 'Başlık giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen başlık giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Project Name Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Proje Adı",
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
                            controller: projectNameController,
                            decoration: InputDecoration(
                              //labelText: 'Proje Adı giriniz...',
                              hintText: 'Proje Adı giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen proje Adı giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Start Date Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Başlangıç Tarihi",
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
                          controller: taskStartDateController,
                          decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.calendar_month)),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('dd/MM/yyyy').format(pickedDate);
                              taskStartDateController.text = formattedDate;
                            }
                          },
                        ),
                      ),

                      // End Date Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Bitiş Tarihi",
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
                          controller: taskEndDateController,
                          decoration: InputDecoration(
                              //labelText: 'Tarih (dd/MM/yyyy)',
                              hintText: 'Tarih giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(Icons.calendar_month)),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('dd/MM/yyyy').format(pickedDate);
                              taskEndDateController.text = formattedDate;
                            }
                          },
                        ),
                      ),

                      // Responsible Person Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            Text("Sorumlu Kişi",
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
                            controller: persAppointController,
                            decoration: InputDecoration(
                              //labelText: 'Sorumlu Kişi giriniz...',
                              hintText: 'Sorumlu Kişi giriniz...',
                              hintStyle:
                                  TextStyle(fontSize: 14, color: Colors.grey),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Lütfen Sorumlu Kişi giriniz';
                              }
                              return null;
                            }),
                      ),

                      // Comment Field
                      Container(
                        margin: EdgeInsets.only(left: 8.0, right: 8.0),
                        child: Row(
                          children: [
                            Text("Açıklama",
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
                          maxLines: 4,
                          controller: commentController,
                          decoration: InputDecoration(
                            //labelText: 'Açıklama giriniz...',
                            hintText: 'Açıklama giriniz...',
                            hintStyle:
                                TextStyle(fontSize: 14, color: Colors.grey),
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          /*validator: (value) {
                            if (value!.isEmpty) {
                              return 'Lütfen açıklama giriniz';
                            }
                            return null;
                          },*/
                        ),
                      ),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final updatedTask = KanbanTask(
                        id: task.id,
                        taskTitle: titleController.text,
                        projectName: projectNameController.text,
                        persAppoint: persAppointController.text,
                        taskStartDate: taskStartDateController.text,
                        taskEndDate: taskEndDateController.text,
                        comment: commentController.text,
                        column: task.column,
                      );
                      // 3. DOĞRUDAN ActivityDB'ye UPDATE aktivitesi ekle
                      await FirebaseFirestore.instance
                          .collection("ActivityDB")
                          .add({
                        'id': task.id,
                        'type': 'update',
                        'title': 'Görev Güncelledi',
                        'description':
                            '${titleController.text} görevi güncellendi. ',
                        'date': Timestamp.now(),
                        'user': Hive.box("userbox").get("name").toString(),
                        'color': 'orange',
                      });
                      try {
                        await provider.updateTask(updatedTask);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('Görev başarıyla güncellendi')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Güncelleme başarısız: $e')),
                        );
                      }
                    }
                  },
                  child: Text('Güncelle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteTask(
      BuildContext context, KanbanTask task, String taskTitle) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(
              child: Text(
            'Görevi Sil',
            style: TextStyle(color: Colors.red),
          )),
          content: Text('Bu görevi silmek istediğinizden emin misiniz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('İptal'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await Provider.of<KanbanTakProvider>(context, listen: false)
                      .deleteTask(task);
                  // 2. DOĞRUDAN ActivityDB'ye DELETE aktivitesi ekle
                  await FirebaseFirestore.instance
                      .collection("ActivityDB")
                      .add({
                    'id': task,
                    'type': 'delete',
                    'title': 'Görev Sildi',
                    'description': '$taskTitle görevi silindi',
                    'date': Timestamp.now(),
                    'user': Hive.box("userbox").get("name").toString(),
                    'color': 'red',
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Görev başarıyla silindi')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Silme işlemi başarısız: $e')),
                  );
                }
              },
              child: Text('Sil', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
