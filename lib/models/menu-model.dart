import 'package:flutter/cupertino.dart';

class MenuModel{
  final IconData? iconData;
  final String title;
  final List<MenuModel>? subMenuItems;
  final int? pageIndex;
  MenuModel({this.iconData, required this.title, this.subMenuItems, this.pageIndex});
}