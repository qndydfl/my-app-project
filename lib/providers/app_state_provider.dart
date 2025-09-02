import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

enum UserMode { driver, passenger }

class AppStateProvider extends ChangeNotifier {
  UserMode _userMode = UserMode.passenger;
  Position? _currentPosition;
  String? _selectedVehicle;
  DateTime? _selectedDateTime;
  
  // Getters
  UserMode get userMode => _userMode;
  Position? get currentPosition => _currentPosition;
  String? get selectedVehicle => _selectedVehicle;
  DateTime? get selectedDateTime => _selectedDateTime;
  
  // Setters
  void setUserMode(UserMode mode) {
    _userMode = mode;
    notifyListeners();
  }
  
  void setCurrentPosition(Position position) {
    _currentPosition = position;
    notifyListeners();
  }
  
  void setSelectedVehicle(String vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }
  
  void setSelectedDateTime(DateTime dateTime) {
    _selectedDateTime = dateTime;
    notifyListeners();
  }
}
