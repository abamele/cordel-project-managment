// providers/kanban_provider.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/kanban-column.dart';
import '../models/kanban-task.dart';
import '../models/role.dart';
import '../models/users.dart';

class KanbanTakProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _documentId = 'wx4MBPzn4NwLOm5E3Uqu'; // Your document ID
  int _todayTaskCount=0;
  int _totalTasks=0;

  final List<String> _columnNames = [
    'PLANLAMA',
    'TASARIM & MÜHENDİSLİK',
    'KURULUM',
    'TEST & ONAY',
    'DEVREYE ALINDI'
  ];

  int get todayTaskCount => _todayTaskCount;
  int get totalTasks => _totalTasks;
  Map<String, KanbanColumn> _columns = {};
  KanbanTask? _draggedItem;
  String? _draggedItemColumn;
  Users? _currentUser;

  // Getters
  List<String> get columnNames => _columnNames;
  Map<String, KanbanColumn> get columns => _columns;
  KanbanTask? get draggedItem => _draggedItem;
  String? get draggedItemColumn => _draggedItemColumn;

  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewTask => KanbanTask.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateTask => KanbanTask.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditTask => KanbanTask.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteTask => KanbanTask.canUserPerformAction(_currentUser, Perm.delete);

// Initialize the board with empty columns if document doesn't exist
  Future<void> _initializeBoard() async {
    final doc = await _firestore.collection('KanbanTaskDB').doc(_documentId).get();
    if (!doc.exists) {
      Map<String, dynamic> initialData = {};
      for (var column in _columnNames) {
        initialData[column] = {'tasks': []};
      }
      await _firestore.runTransaction((transaction) async {
        transaction.set(
          _firestore.collection('KanbanTaskDB').doc(_documentId),
          initialData,
        );
      });
    }
  }

  // Fetch data from Firebase
  Future<void> fetchKanbanData() async {
    try {
      if (!canViewTask) {
        throw Exception('User does not have permission to edit offers');
      }
      await _initializeBoard(); // Ensure document exists

      final snapshot = await _firestore.collection('KanbanTaskDB').doc(_documentId).get();

      if (snapshot.exists) {
        final data = snapshot.data()!;
        Map<String, KanbanColumn> newColumns = {};

        for (var columnName in _columnNames) {
          if (data.containsKey(columnName)) {
            newColumns[columnName] = KanbanColumn.fromMap(data[columnName], columnName);
          } else {
            newColumns[columnName] = KanbanColumn(name: columnName, tasks: []);
          }
        }

        _columns = newColumns;
        // Bugünkü görev sayısını yeniden hesapla
        _calculateTodayTaskCount();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching kanban data: $e');
    }
  }

  // Set dragged item
  void setDraggedItem(KanbanTask? item, String? column) {
    _draggedItem = item;
    _draggedItemColumn = column;
    notifyListeners();
  }

  // Move task between columns
  Future<void> moveTask(KanbanTask task, String fromColumn, String toColumn) async {
    if (!_columns.containsKey(fromColumn) || !_columns.containsKey(toColumn)) return;

    final originalIndex = _columns[fromColumn]!.tasks.indexWhere((t) => t.id == task.id);
    final updatedTask = task.copyWith(column: toColumn);

    // Optimistic update
    _columns[fromColumn]!.tasks.removeAt(originalIndex);
    _columns[toColumn]!.tasks.insert(0, updatedTask);
    notifyListeners();

    try {
      await _firestore.collection('KanbanTaskDB').doc(_documentId).update({
        fromColumn: _columns[fromColumn]!.toMap(),
        toColumn: _columns[toColumn]!.toMap(),
      });
    } catch (e) {
      debugPrint('Error moving task: $e');
      // rollback if failed
      _columns[toColumn]!.tasks.removeAt(0);
      _columns[fromColumn]!.tasks.insert(originalIndex, task);
      notifyListeners();
    }
  }

  // Add new task - Güncellenmiş versiyon
  Future<void> addTask(String columnName, KanbanTask newTask) async {
    if (!_columns.containsKey(columnName)) return;
    try {
      if (!canCreateTask) {
        throw Exception('User does not have permission to create tasks');
      }
      await _firestore.runTransaction((transaction) async {
        // Add to local state
        _columns[columnName]?.tasks.insert(0, newTask);

        // Update in Firebase within transaction
        transaction.update(
          _firestore.collection('KanbanTaskDB').doc(_documentId),
          {
            columnName: _columns[columnName]?.toMap(),
          },
        );
      });

      // Bugünkü görev sayısını yeniden hesapla
      _calculateTodayTaskCount();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding task: $e');
      // Revert changes if Firebase update fails
      _columns[columnName]?.tasks.remove(newTask);
      notifyListeners();
      rethrow;
    }
  }

  // Bugünkü görev sayısını hesaplayan yardımcı metod - GÜNCELLENMİŞ VERSİYON
  void _calculateTodayTaskCount() {
    final today = DateTime.now();
    final todayDate =
        "${today.day.toString().padLeft(2, '0')}/${today.month.toString().padLeft(2, '0')}/${today.year}";

    _todayTaskCount = 0;
    _totalTasks = 0;

    // Tüm kolonlardaki görevleri kontrol et
    for (var column in _columns.values) {
      for (var task in column.tasks) {
        _totalTasks++; // Toplam görev sayısını artır
        // Bugün biten görevleri kontrol et
        if (task.taskEndDate != null && task.taskEndDate!.isNotEmpty) {
          final taskDateString = task.taskEndDate!;
          if (taskDateString == todayDate) {
            _todayTaskCount++;
          }
        }
      }
    }
  }

  // Reorder task within the same column
  Future<void> reorderTask(String columnName, int oldIndex, int newIndex) async {
    try {
      final column = _columns[columnName];
      if (column != null) {
        await _firestore.runTransaction((transaction) async {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }

          final task = column.tasks.removeAt(oldIndex);
          column.tasks.insert(newIndex, task);

          // Update in Firebase within transaction
          transaction.update(
            _firestore.collection('KanbanTaskDB').doc(_documentId),
            {
              columnName: column.toMap(),
            },
          );
        });
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error reordering task: $e');
      // Revert changes if Firebase update fails
      final column = _columns[columnName];
      if (column != null) {
        final task = column.tasks.removeAt(newIndex);
        column.tasks.insert(oldIndex, task);
        notifyListeners();
      }
    }
  }


// Update task
  Future<void> updateTask(KanbanTask updatedTask) async {
    try {
      if (!canEditTask) {
        throw Exception('User does not have permission to edit offers');
      }
      // Find the column where this task exists
      final column = updatedTask.column;
      if (!_columns.containsKey(column)) return;
      await _firestore.runTransaction((transaction) async {
        // Find and replace the task
        final index = _columns[column]!.tasks.indexWhere((t) => t.id == updatedTask.id);
        if (index != -1) {
          _columns[column]!.tasks[index] = updatedTask;

          // Update in Firebase within transaction
          transaction.update(
            _firestore.collection('KanbanTaskDB').doc(_documentId),
            {
              column: _columns[column]?.toMap(),
            },
          );
        }
      });

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating task: $e');
      rethrow;
    }
  }

// Delete task
  Future<void> deleteTask(KanbanTask task) async {
    try {
      if (!canDeleteTask) {
        throw Exception('User does not have permission to edit offers');
      }
      final column = task.column;
      if (!_columns.containsKey(column)) return;

      await _firestore.runTransaction((transaction) async {
        // Remove from local state
        _columns[column]?.tasks.removeWhere((t) => t.id == task.id);

        // Update in Firebase within transaction
        transaction.update(
          _firestore.collection('KanbanTaskDB').doc(_documentId),
          {
            column: _columns[column]?.toMap(),
          },
        );
      });

      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow;
    }
  }
}