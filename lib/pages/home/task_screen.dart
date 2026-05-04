import 'package:flutter/material.dart';
import 'package:strinkit/common/common_background.dart';

class TaskScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _TaskScreen();
}

class _TaskScreen extends State<TaskScreen> {
  @override
  Widget build(BuildContext context) {
    return CommonBackground(child: Text("Tasks"));
  }
}
