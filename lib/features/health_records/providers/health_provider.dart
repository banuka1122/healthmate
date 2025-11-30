import 'package:flutter/material.dart';
import '../models/health_record.dart';
import '../data/database_helper.dart';

class HealthProvider extends ChangeNotifier {
  List<HealthRecord> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<HealthRecord> get records => _records;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize and load all records
  Future<void> loadRecords() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _records = await DatabaseHelper.instance.getAllRecords();
    } catch (e) {
      _errorMessage = 'Failed to load records: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new record
  Future<bool> addRecord(HealthRecord record) async {
    try {
      await DatabaseHelper.instance.insertRecord(record);
      await loadRecords(); // Refresh the list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add record: $e';
      notifyListeners();
      return false;
    }
  }

  // Update existing record
  Future<bool> updateRecord(HealthRecord record) async {
    try {
      await DatabaseHelper.instance.updateRecord(record);
      await loadRecords(); // Refresh the list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update record: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete a record
  Future<bool> deleteRecord(int id) async {
    try {
      await DatabaseHelper.instance.deleteRecord(id);
      await loadRecords(); // Refresh the list
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete record: $e';
      notifyListeners();
      return false;
    }
  }

  // Search records by date
  Future<List<HealthRecord>> searchByDate(String date) async {
    try {
      return await DatabaseHelper.instance.getRecordsByDate(date);
    } catch (e) {
      _errorMessage = 'Failed to search records: $e';
      notifyListeners();
      return [];
    }
  }

  // Get today's summary
  Map<String, int> getTodaysSummary() {
    final today = DateTime.now();
    final todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final todayRecords = _records
        .where((record) => record.date == todayString)
        .toList();

    int totalSteps = 0;
    int totalCalories = 0;
    int totalWater = 0;

    for (var record in todayRecords) {
      totalSteps += record.steps;
      totalCalories += record.calories;
      totalWater += record.water;
    }

    return {
      'steps': totalSteps,
      'calories': totalCalories,
      'water': totalWater,
    };
  }
}
