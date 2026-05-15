import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:universal_html/html.dart' as html;
import '../../models/project.dart';

class ProjectDetailsCard extends StatefulWidget {
  ProjectDetailsCard(
      {super.key, required this.borderColor, required this.project});
  final Color borderColor;
  final ProjectModel project;

  @override
  State<ProjectDetailsCard> createState() => _ProjectDetailsCardState();
}

class _ProjectDetailsCardState extends State<ProjectDetailsCard> {

  @override
  Widget build(BuildContext context) {

    return Responsive(
      mobile: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          //Card Tab
          Align(
            heightFactor: .9,
            alignment: Alignment.topLeft,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              height: 30,
              width: 70,
              decoration: BoxDecoration(
                  color: widget.borderColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10),
                  )),
              child: Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
          //Card Body
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 10),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: widget.borderColor, // Moved color inside decoration
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                  topRight: Radius.circular(20)),
            ),
            //Card Body
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.all(10),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //Name and Role
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10.0,
                          top: 10.0,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_2_outlined,
                              size: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Proje Kodu:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.projectCode}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10.0,
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/round-pushpin.png",
                              height: 20,
                              width: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Proje Adı:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.projectName}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.calendar,
                              size: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Kurulum Tarihi:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.constructionDate}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/lightning_PNG39.png",
                              height: 20,
                              width: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Kurulu Güç (kWp):",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.installedCapacity}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.location_solid,
                              size: 20,
                              color: Colors.red,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Konum:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.location}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/vertical-traffic-light.png",
                              height: 20,
                              width: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Durum:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.projectState}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_2_outlined,
                              size: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Müşteri Adı:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("${widget.project.customerName}",
                                style: TextStyle(fontSize: 11))
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_2_outlined,
                              size: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Proje Yöneticisi:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "${widget.project.projectManager}",
                              style: TextStyle(fontSize: 11),
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Row(
                          children: [
                            Text(
                              "Not:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.6,
                              child: Text("${widget.project.notes}",
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                  style: TextStyle(fontSize: 11)),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  /*Container(
                    margin: EdgeInsets.all(20),
                    height: double.infinity,
                    width: 3,
                    color: Colors.grey,
                  ),
                  Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 10.0, top: 20),
                            child: Row(
                              children: [
                                Text(
                                  "Ek Dosyalar:",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 10.0),
                                  child: Row(
                                    children: [
                                      Text(
                                        "Proje çizimi:",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      widget.project.projectDesignFile != null &&
                                          widget.project.projectDesignFile!
                                              .isNotEmpty
                                          ? GestureDetector(
                                        onTap: () {
                                          print("object");
                                          _openFile(
                                              widget.project
                                                  .projectDesignFile!,
                                              context);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              MaterialCommunityIcons
                                                  .file_pdf,
                                              color: Colors.red,
                                              size: 30,
                                            ),
                                            SizedBox(width: 3),
                                            //Icon(Icons.visibility_outlined, color: Colors.blue),
                                          ],
                                        ),
                                      )
                                          : Text("Yok"),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "Ruhsat dosyası:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    widget.project.licenseFile != null &&
                                        widget.project.licenseFile!.isNotEmpty
                                        ? InkWell(
                                      onTap: () {
                                        _openFile(
                                            widget.project.licenseFile!,
                                            context);
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            MaterialCommunityIcons.file_pdf,
                                            color: Colors.red,
                                            size: 30,
                                          ),
                                          SizedBox(width: 3),
                                          //Icon(Icons.visibility_outlined, color: Colors.blue),
                                        ],
                                      ),
                                    )
                                        : Text("Yok"),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "Kabul belgesi:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    widget.project.acceptanceFile != null &&
                                        widget.project.acceptanceFile!
                                            .isNotEmpty
                                        ? InkWell(
                                      onTap: () {
                                        _openFile(
                                            widget.project.acceptanceFile!,
                                            context);
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            MaterialCommunityIcons.file_pdf,
                                            color: Colors.red,
                                            size: 30,
                                          ),
                                          SizedBox(width: 3),
                                          //Icon(Icons.visibility_outlined, color: Colors.blue),
                                        ],
                                      ),
                                    )
                                        : Text("Yok"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 10.0,
                              top: 20.0,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  "Not:",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text("${widget.project.notes}",
                                    style: TextStyle(fontSize: 16))
                              ],
                            ),
                          ),
                        ],
                      ))*/
                ],
              ),
            ),
          )
        ],
      ),
      tablet: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Card Tab
          Align(
            heightFactor: .9,
            alignment: Alignment.centerLeft,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 40),
              height: 30,
              width: 70,
              decoration: BoxDecoration(
                  color: widget.borderColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10),
                  )),
              child: Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
          //Card Body
          Expanded(
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 20),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: widget.borderColor, // Moved color inside decoration
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                      topRight: Radius.circular(20)),
                ),
                //Card Body
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            //Name and Role
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 10.0,
                                top: 20.0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.person_2_outlined,
                                    size: 30,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Proje Kodu:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.projectCode}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 10.0,
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    "assets/round-pushpin.png",
                                    height: 20,
                                    width: 20,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Proje Adı:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.projectName}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.calendar,
                                    size: 20,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Kurulum Tarihi:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.constructionDate}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Image.asset(
                                    "assets/lightning_PNG39.png",
                                    height: 20,
                                    width: 20,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Kurulu Güç (kWp):",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.installedCapacity}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.location_solid,
                                    size: 20,
                                    color: Colors.red,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Konum:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.location}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Image.asset(
                                    "assets/vertical-traffic-light.png",
                                    height: 20,
                                    width: 20,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Durum:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.projectState}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.person_2_outlined,
                                    size: 20,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Müşteri Adı:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("${widget.project.customerName}",
                                      style: TextStyle(fontSize: 12))
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.person_2_outlined,
                                    size: 20,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Proje Yöneticisi:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "${widget.project.projectManager}",
                                    style: TextStyle(fontSize: 12),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.all(20),
                        height: double.infinity,
                        width: 3,
                        color: Colors.grey,
                      ),
                      /*Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 10.0, top: 20),
                                child: Row(
                                  children: [
                                    Text(
                                      "Ek Dosyalar:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    textAlign: TextAlign.start,
                                    "Proje çizimi:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  widget.project.projectDesignFile != null &&
                                      widget.project.projectDesignFile!
                                          .isNotEmpty
                                      ? GestureDetector(
                                    onTap: () {
                                      print("object");
                                      _openFile(
                                          widget.project
                                              .projectDesignFile!,
                                          context);
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          MaterialCommunityIcons
                                              .file_pdf,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        SizedBox(width: 3),
                                        //Icon(Icons.visibility_outlined, color: Colors.blue),
                                      ],
                                    ),
                                  )
                                      : Text("Yok"),
                                ],
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    textAlign: TextAlign.start,
                                    "Ruhsat dosyası:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  widget.project.licenseFile != null &&
                                      widget.project.licenseFile!.isNotEmpty
                                      ? InkWell(
                                    onTap: () {
                                      _openFile(
                                          widget.project.licenseFile!,
                                          context);
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          MaterialCommunityIcons.file_pdf,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        SizedBox(width: 3),
                                        //Icon(Icons.visibility_outlined, color: Colors.blue),
                                      ],
                                    ),
                                  )
                                      : Text("Yok"),
                                ],
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    textAlign: TextAlign.start,
                                    "Kabul belgesi:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  widget.project.acceptanceFile != null &&
                                      widget.project.acceptanceFile!
                                          .isNotEmpty
                                      ? InkWell(
                                    onTap: () {
                                      _openFile(
                                          widget.project.acceptanceFile!,
                                          context);
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          MaterialCommunityIcons.file_pdf,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        SizedBox(width: 3),
                                        //Icon(Icons.visibility_outlined, color: Colors.blue),
                                      ],
                                    ),
                                  )
                                      : Text("Yok"),
                                ],
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 10.0,
                                  top: 20.0,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      textAlign: TextAlign.start,
                                      "Not:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Text("${widget.project.notes}",
                                        style: TextStyle(fontSize: 12))
                                  ],
                                ),
                              ),
                            ],
                          ))*/
                    ],
                  ),
                ),
              ))
        ],
      ),
      desktop: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Card Tab
          Align(
            heightFactor: .9,
            alignment: Alignment.centerLeft,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 40),
              height: 30,
              width: 70,
              decoration: BoxDecoration(
                  color: widget.borderColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10),
                  )),
              child: Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
          //Card Body
          Expanded(
              child: Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 40),
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: widget.borderColor, // Moved color inside decoration
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                  topRight: Radius.circular(20)),
            ),
            //Card Body
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //Name and Role
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 10.0,
                            top: 20.0,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person_2_outlined,
                                size: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Proje Kodu:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.projectCode}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 10.0,
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                "assets/round-pushpin.png",
                                height: 30,
                                width: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Proje Adı:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.projectName}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.calendar,
                                size: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Kurulum Tarihi:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.constructionDate}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Row(
                            children: [
                              Image.asset(
                                "assets/lightning_PNG39.png",
                                height: 30,
                                width: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Kurulu Güç (kWp):",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.installedCapacity}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.location_solid,
                                size: 30,
                                color: Colors.red,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Konum:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.location}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Row(
                            children: [
                              Image.asset(
                                "assets/vertical-traffic-light.png",
                                height: 30,
                                width: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Durum:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.projectState}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person_2_outlined,
                                size: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Müşteri Adı:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("${widget.project.customerName}",
                                  style: TextStyle(fontSize: 16))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person_2_outlined,
                                size: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Proje Yöneticisi:",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                "${widget.project.projectManager}",
                                style: TextStyle(fontSize: 16),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.all(20),
                    height: double.infinity,
                    width: 3,
                    color: Colors.grey,
                  ),
                  Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          /*Padding(
                            padding: const EdgeInsets.only(left: 10.0, top: 20),
                            child: Row(
                              children: [
                                Text(
                                  "Ek Dosyalar:",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 10.0),
                                  child: Row(
                                    children: [
                                      Text(
                                        "Proje çizimi:",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      widget.project.projectDesignFile != null &&
                                              widget.project.projectDesignFile!
                                                  .isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                print("object");
                                                _openFile(
                                                    widget.project
                                                        .projectDesignFile!,
                                                    context);
                                              },
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    MaterialCommunityIcons
                                                        .file_pdf,
                                                    color: Colors.red,
                                                    size: 30,
                                                  ),
                                                  SizedBox(width: 3),
                                                  //Icon(Icons.visibility_outlined, color: Colors.blue),
                                                ],
                                              ),
                                            )
                                          : Text("Yok"),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "Ruhsat dosyası:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    widget.project.licenseFile != null &&
                                            widget.project.licenseFile!.isNotEmpty
                                        ? InkWell(
                                            onTap: () {
                                              _openFile(
                                                  widget.project.licenseFile!,
                                                  context);
                                            },
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  MaterialCommunityIcons.file_pdf,
                                                  color: Colors.red,
                                                  size: 30,
                                                ),
                                                SizedBox(width: 3),
                                                //Icon(Icons.visibility_outlined, color: Colors.blue),
                                              ],
                                            ),
                                          )
                                        : Text("Yok"),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "Kabul belgesi:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    widget.project.acceptanceFile != null &&
                                            widget.project.acceptanceFile!
                                                .isNotEmpty
                                        ? InkWell(
                                            onTap: () {
                                              _openFile(
                                                  widget.project.acceptanceFile!,
                                                  context);
                                            },
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  MaterialCommunityIcons.file_pdf,
                                                  color: Colors.red,
                                                  size: 30,
                                                ),
                                                SizedBox(width: 3),
                                                //Icon(Icons.visibility_outlined, color: Colors.blue),
                                              ],
                                            ),
                                          )
                                        : Text("Yok"),
                                  ],
                                ),
                              ),
                            ],
                          ),*/
                          SizedBox(
                            height: 10,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 10.0,
                              top: 20.0,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  "Not:",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text("${widget.project.notes}",
                                    style: TextStyle(fontSize: 16))
                              ],
                            ),
                          ),
                        ],
                      ))
                ],
              ),
            ),
          ))
        ],
      ),
    );
  }

  Future<void> _openFile(String fileUrl, BuildContext context) async {
    print('Attempting to open file: $fileUrl');

    try {
      final uri = Uri.parse(fileUrl);
      print('Parsed URI: $uri');

      if (kIsWeb) {
        print('Opening in web browser...');
        html.window.open(fileUrl, '_blank');
        print('Web window opened successfully');
      } else {
        print('Checking if URL can be launched...');
        final canLaunch = await canLaunchUrl(uri);
        print('Can launch: $canLaunch');

        if (canLaunch) {
          print('Launching URL...');
          await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          print('URL launched successfully');
        } else {
          print('Cannot launch URL');
          throw 'Dosya açılamadı. Uygun uygulama bulunamadı.';
        }
      }
    } catch (e) {
      print('Error details: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dosya açılamadı: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}
