import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (!Responsive.isLargeScreen(context))
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: InkWell(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(
                  Icons.menu,
                  size: 25,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        if (!Responsive.isSmallScreen(context))
          Expanded(
              child: Container(
                margin: EdgeInsets.all(20),
                child: TextField(
                            decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.transparent)),
                  border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.blue)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  hintText: 'Search',
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey,
                    size: 21,
                  )),
                          ),
              )),
        if (Responsive.isSmallScreen(context))
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.search,
                  size: 25,
                  color: Colors.black,
                ),
                onPressed: () {},
              ),
              InkWell(
                onTap:  () => Scaffold.of(context).openEndDrawer(),
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  child: Image.asset("assets/afro cordel logo.jpg"),
                ),
              )
            ],
          )
      ],
    );
  }
}
