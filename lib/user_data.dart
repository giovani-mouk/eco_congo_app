import 'package:flutter/material.dart';

class UserData {
  static String? _connectedUserName;
  static String? _connectedUserEmail;
  static String? _connectedUserPhone;
  static String? _connectedUserQuartier;

  static String? get connectedUserName => _connectedUserName;
  static String? get connectedUserEmail => _connectedUserEmail;
  static String? get connectedUserPhone => _connectedUserPhone;
  static String? get connectedUserQuartier => _connectedUserQuartier;
  
  static void setUser(String name, String email, String phone, String quartier) {
    _connectedUserName = name;
    _connectedUserEmail = email;
    _connectedUserPhone = phone;
    _connectedUserQuartier = quartier;
  }
  
  static void logout() {
    _connectedUserName = null;
    _connectedUserEmail = null;
    _connectedUserPhone = null;
    _connectedUserQuartier = null;
  }
}
