
import 'package:flutter/material.dart';
import 'package:task_manager/views/login_page.dart';

abstract class Routeur {
  static const String  routeInitiale = "/page-acceuil";
  static final Map<String, WidgetBuilder> routes = {
    routeInitiale:(context) => LoginPage(),
  };
}