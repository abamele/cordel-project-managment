import 'package:cordelprojectmanagement/data/side-menu-data.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../data/public-side-menu-data.dart';

class PublicSideMenuWidget extends StatefulWidget {
  final Function(int) onItemSelected;
  const PublicSideMenuWidget({super.key, required this.onItemSelected});

  @override
  State<PublicSideMenuWidget> createState() => _PublicSideMenuWidgetState();
}

class _PublicSideMenuWidgetState extends State<PublicSideMenuWidget> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final data = PublicSideMenuData();
    return Container(
      color: Color(0xFF1E3A8A),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
      child: ListView.builder(
          itemCount: data.menu.length,
          itemBuilder: (context, index) => BuildMenuEntry(data, index)),
    );
  }

  Widget BuildMenuEntry(PublicSideMenuData data, int index) {
    final menuItem = data.menu[index];
    final isSelected = selectedIndex == index;

    // Check if this menu has submenus
    if (menuItem.subMenuItems != null && menuItem.subMenuItems!.isNotEmpty) {
      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 10),
          iconColor: Colors.white,
          collapsedIconColor: Colors.grey,
          leading: Icon(menuItem.iconData ?? Icons.folder, color: Colors.grey),
          title: Text(
            menuItem.title,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          children: menuItem.subMenuItems!.map((subItem) {
            final isSubSelected = selectedIndex == subItem.pageIndex;
            return InkWell(
              onTap: () {
                if (subItem.pageIndex != null) {
                  widget.onItemSelected(subItem.pageIndex!);
                  selectedIndex = subItem.pageIndex!;
                }
                if (!Responsive.isLargeScreen(context)) {
                  Navigator.of(context).pop();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(6.0)),
                  color: isSubSelected ? Color(0xff88b2ac) : Colors.transparent,
                ),
                child: Row(
                  children: [
                    if (subItem.iconData != null)
                      Icon(subItem.iconData, color: isSubSelected ? Colors.black : Colors.grey, size: 18),
                    SizedBox(width: 8),
                    Text(
                      subItem.title,
                      style: TextStyle(color: isSubSelected ? Colors.black : Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    } else {
      // Normal single menu item
      return InkWell(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });
          widget.onItemSelected(index);
          if (!Responsive.isLargeScreen(context)) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(6.0)),
            color: isSelected ? Color(0xff88b2ac) : Colors.transparent,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13.0, vertical: 7),
                child: Icon(
                  menuItem.iconData,
                  color: isSelected ? Colors.black : Colors.grey,
                ),
              ),
              Text(
                menuItem.title,
                style: TextStyle(
                    fontSize: 14,
                    color: isSelected ? Colors.black : Colors.grey,
                    fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal),
              ),
            ],
          ),
        ),
      );
    }
  }
}
