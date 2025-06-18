import 'package:flutter/material.dart';

class SignupController extends ChangeNotifier {
  int currentPage = 0;
  final pageController = PageController();

  void nextPage() {
    if (currentPage < 3) {
      currentPage++;
      pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      notifyListeners();
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      currentPage--;
      pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      notifyListeners();
    }
  }
}