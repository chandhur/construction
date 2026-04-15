import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  bool _showCalculatorResult = false;
  double _estimatedCost = 0;
  double _costLow = 0;
  double _costHigh = 0;
  String _selectedPackage = 'Premium';
  double _landSize = 0;
  int _floors = 1;

  final List<int> _savedDesigns = [];
  int _currentNavIndex = 0;

  bool get showCalculatorResult => _showCalculatorResult;
  double get estimatedCost => _estimatedCost;
  double get costLow => _costLow;
  double get costHigh => _costHigh;
  String get selectedPackage => _selectedPackage;
  double get landSize => _landSize;
  int get floors => _floors;
  List<int> get savedDesigns => List.unmodifiable(_savedDesigns);
  int get currentNavIndex => _currentNavIndex;

  void calculateCost({
    required double landSize,
    required int floors,
    required String package,
  }) {
    _landSize = landSize;
    _floors = floors;
    _selectedPackage = package;

    final Map<String, List<double>> rates = {
      'Basic': [1500.0, 2000.0],
      'Premium': [2200.0, 2800.0],
      'Luxury': [3500.0, 4500.0],
    };

    final rateRange = rates[package] ?? rates['Premium']!;
    _costLow = landSize * rateRange[0] * floors;
    _costHigh = landSize * rateRange[1] * floors;
    _estimatedCost = ((_costLow + _costHigh) / 2);
    _showCalculatorResult = true;
    notifyListeners();
  }

  void toggleSaveDesign(int id) {
    if (_savedDesigns.contains(id)) {
      _savedDesigns.remove(id);
    } else {
      _savedDesigns.add(id);
    }
    notifyListeners();
  }

  bool isDesignSaved(int id) => _savedDesigns.contains(id);

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  void resetCalculator() {
    _showCalculatorResult = false;
    _estimatedCost = 0;
    _costLow = 0;
    _costHigh = 0;
    notifyListeners();
  }
}
