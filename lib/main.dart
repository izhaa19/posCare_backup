import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'utils/SessionManager.dart';
import 'utils/NotificationService.dart';
import 'MainActivity.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await SessionManager.getInstance().init();
  await NotificationService().init();
  runApp(const MainActivity());
}
