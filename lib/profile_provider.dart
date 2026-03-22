import 'dart:io';
import 'package:flutter/material.dart';

class ProfileProvider extends ChangeNotifier {
  String userName = "Admin";
  File? profileImage;

  void changeName(String newName) {
    userName = newName;
    notifyListeners();
  }

  void changeImage(File newImage) {
    profileImage = newImage;
    notifyListeners();
  }
}