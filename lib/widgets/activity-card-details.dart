import 'package:cordelprojectmanagement/data/card-data-details.dart';
import 'package:cordelprojectmanagement/providers/material-stock-provider.dart';
import 'package:cordelprojectmanagement/providers/task-provider.dart';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:cordelprojectmanagement/widgets/costum-card-widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/activity.dart';
import '../providers/activity-provider.dart';
import '../providers/kanban-task-provider.dart';
import '../providers/offer-provider.dart';
import '../providers/project-list-provider.dart';
import '../providers/project-provider.dart';

class ActivityDetailsCard extends StatefulWidget {
  const ActivityDetailsCard({super.key});

  @override
  State<ActivityDetailsCard> createState() => _ActivityDetailsCardState();
}

class _ActivityDetailsCardState extends State<ActivityDetailsCard> {
  final cardDetails = CardDetails();

  @override
  Widget build(BuildContext context) {
    ProjectProvider projectProvider = Provider.of(context);
    projectProvider.getProjectData();
    OfferProvider offerProvider = Provider.of(context);
    offerProvider.getOfferData();
    KanbanTakProvider kanbanTakProvider = Provider.of(context);
    kanbanTakProvider.fetchKanbanData();
    MaterialStockProvider materialStockProvider = Provider.of(context);
    materialStockProvider.getMaterialStockData();
    ActivityProvider activityProvider = Provider.of<ActivityProvider>(context);
    activityProvider.getActivityData();

    return Responsive(
      mobile: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(10),
            child: Column(
              children: [
                // Başlık
                Container(
                  alignment: Alignment.center,
                  height: 40,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xff161f46),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                    ),
                  ),
                  child: const Text(
                    "SON AKTİVİTELER",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Aktivite Listesi
                if (activityProvider.latestActivities.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      "Henüz aktivite bulunmamaktadır",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ...activityProvider.latestActivities.map((activity) {
                    return _buildActivityItem(activity);
                  }).toList(),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      height: MediaQuery.of(context).size.height * 0.4,
                      margin: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: Color(0xffb6dddd),
                          borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.only(left: 8.0, top: 25, right: 8.0),
                                  child: Icon(
                                    CupertinoIcons.sun_min,
                                    color: Colors.yellow,
                                    size: 20,
                                  ),
                                ),
                                Column(
                                  children: [
                                    Text(
                                      "Aktif Proje Sayısı",
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 15.0, bottom: 4),
                                      child: Text(
                                        "${projectProvider.activeProjectCount}",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              '',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width * 0.55,
                                child: CustomCardWidget(
                                  color: Color(0xff1e9efb),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(left: 3.0, right: 10),
                                            child: Image.asset(
                                              alignment: Alignment.center,
                                              "assets/belge.png",
                                              height: 25,
                                              width: 25,
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                margin:
                                                const EdgeInsets.only(top: 5.0, right: 10),
                                                child: Text( "Bekleyen Teklifler",
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 5.0, bottom: 4),
                                                child: Text("${offerProvider.pendingOffersCount}",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.55,
                                child: CustomCardWidget(
                                  color: Colors.red,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(left: 3.0, right: 10),
                                            child: Image.asset(
                                              alignment: Alignment.center,
                                              "assets/warning.png",
                                              height: 25,
                                              width: 25,
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                margin:
                                                const EdgeInsets.only(top: 5.0, right: 10),
                                                child: Text( "Kritik Malzeme Stoğu",
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 5.0, bottom: 4),
                                                child: Text("${materialStockProvider.criticalMaterialsCount}",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.55,
                                child: CustomCardWidget(
                                  color: Colors.orange,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(left: 3.0, right: 10),
                                            child: Image.asset(
                                              alignment: Alignment.center,
                                              "assets/montaj-icon.png",
                                              height: 25,
                                              width: 25,
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                margin:
                                                const EdgeInsets.only(top: 5.0, right: 10),
                                                child: Text( "Bugünkü Görevler",
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 5.0, bottom: 4),
                                                child: Text("${kanbanTakProvider.todayTaskCount}",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.55,
                                child: CustomCardWidget(
                                  color: Colors.green,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(left: 3.0, right: 10),
                                            child: Image.asset(
                                              alignment: Alignment.center,
                                              "assets/chart.png",
                                              height: 25,
                                              width: 25,
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                margin:
                                                const EdgeInsets.only(top: 5.0, right: 10),
                                                child: Text( "Tamamlanan Projeler",
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 5.0, bottom: 4),
                                                child: Text("${projectProvider.completedProjectsCount}",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ]
                    ),

                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      tablet: Column(
        children: [
          Card(
            //height: MediaQuery.of(context).size.height * 0.35,
            margin: EdgeInsets.all(10),
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    alignment: Alignment.center,
                    height: 40,
                    width: double.infinity,
                    color: Color(0xff161f46),
                    child: Text(
                      "SON AKTİVİTELER",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...activityProvider.activities.take(5).map((activity) {
                    Color activityColor;
                    switch (activity.color) {
                      case 'green':
                        activityColor = Colors.green;
                        break;
                      case 'blue':
                        activityColor = Colors.blueAccent;
                        break;
                      case 'orange':
                        activityColor = Colors.orange;
                        break;
                      case 'purple':
                        activityColor = Colors.purple;
                        break;
                      case 'yellow':
                        activityColor = Colors.yellow;
                        break;
                      case 'red':
                        activityColor = Colors.red;
                        break;
                      default:
                        activityColor = Colors.black;
                    }

                    return Stack(
                      children: [
                        if (activity != activityProvider.activities.last)
                          /*Positioned(
                            left: 73.0,
                            child: Container(
                              height: 80,
                              width: 5.0,
                              color: Colors.grey,
                            ),
                          ),*/
                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(activity.formattedTime,
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                height: 15.0,
                                width: 15.0,
                                decoration: BoxDecoration(
                                    color: activityColor,
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                            Expanded(
                              flex: 6,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${activity.user}: ${activity.title}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      activity.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  margin: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Color(0xffb6dddd),
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                              const EdgeInsets.only(left: 8.0, top: 25, right: 8.0),
                              child: Icon(
                                CupertinoIcons.sun_min,
                                color: Colors.yellow,
                                size: 30,
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  "Aktif Proje Sayısı",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 15.0, bottom: 4),
                                  child: Text(
                                    "${projectProvider.activeProjectCount}",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                        SizedBox(height: 20),
                        Text(
                          '',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.35,
                            margin: EdgeInsets.all(3.0),
                            child: CustomCardWidget(
                              color: Color(0xff1e9efb),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(left: 3.0, right: 10),
                                        child: Image.asset(
                                          alignment: Alignment.center,
                                          "assets/belge.png",
                                          height: 25,
                                          width: 25,
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin:
                                            const EdgeInsets.only(top: 15.0, right: 10),
                                            child: Text( "Bekleyen Teklifler",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 15.0, bottom: 4),
                                            child: Text("${offerProvider.pendingOffersCount}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.35,
                            margin: EdgeInsets.all(3.0),
                            child: CustomCardWidget(
                              color: Colors.red,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(left: 3.0, right: 10),
                                        child: Image.asset(
                                          alignment: Alignment.center,
                                          "assets/warning.png",
                                          height: 25,
                                          width: 25,
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin:
                                            const EdgeInsets.only(top: 15.0, right: 10),
                                            child: Text( "Kritik Malzeme Stoğu",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 15.0, bottom: 4),
                                            child: Text("${materialStockProvider.criticalMaterialsCount}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.35,
                            margin: EdgeInsets.all(3.0),
                            child: CustomCardWidget(
                              color: Colors.orange,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(left: 3.0, right: 10),
                                        child: Image.asset(
                                          alignment: Alignment.center,
                                          "assets/montaj-icon.png",
                                          height: 25,
                                          width: 25,
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin:
                                            const EdgeInsets.only(top: 15.0, right: 10),
                                            child: Text( "Bugünkü Görevler",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 15.0, bottom: 4),
                                            child: Text("${kanbanTakProvider.todayTaskCount}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.35,
                            margin: EdgeInsets.all(3.0),
                            child: CustomCardWidget(
                              color: Colors.green,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(left: 3.0, right: 10),
                                        child: Image.asset(
                                          alignment: Alignment.center,
                                          "assets/chart.png",
                                          height: 25,
                                          width: 25,
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin:
                                            const EdgeInsets.only(top: 15.0, right: 10),
                                            child: Text( "Tamamlanan Projeler",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 15.0, bottom: 4),
                                            child: Text("${projectProvider.completedProjectsCount}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ]
                ),

              ],
            ),
          ),
        ],
      ),
      desktop: Row(
        children: [
          Container(
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Color(0xffb6dddd),
                borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding:
                        const EdgeInsets.only(left: 8.0, top: 25, right: 8.0),
                        child: Icon(
                          CupertinoIcons.sun_min,
                          color: Colors.yellow,
                          size: 30,
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            "Aktif Proje Sayısı",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 15.0, bottom: 4),
                            child: Text(
                              "${projectProvider.activeProjectCount}",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    '',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.16,
                          margin: EdgeInsets.all(3.0),
                          child: CustomCardWidget(
                            color: Color(0xff1e9efb),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(left: 3.0, right: 10),
                                      child: Image.asset(
                                        alignment: Alignment.center,
                                        "assets/belge.png",
                                        height: 25,
                                        width: 25,
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          margin:
                                          const EdgeInsets.only(top: 15.0, right: 10),
                                          child: Text( "Bekleyen Teklifler",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 15.0, bottom: 4),
                                          child: Text("${offerProvider.pendingOffersCount}",
                                            style: TextStyle(
                                              fontSize: 24,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.16,
                          margin: EdgeInsets.all(3.0),
                          child: CustomCardWidget(
                            color: Colors.red,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(left: 3.0, right: 10),
                                      child: Image.asset(
                                        alignment: Alignment.center,
                                        "assets/warning.png",
                                        height: 25,
                                        width: 25,
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          margin:
                                          const EdgeInsets.only(top: 15.0, right: 10),
                                          child: Text( "Kritik Malzeme Stoğu",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 15.0, bottom: 4),
                                          child: Text("${materialStockProvider.criticalMaterialsCount}",
                                            style: TextStyle(
                                              fontSize: 24,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.16,
                          margin: EdgeInsets.all(3.0),
                          child: CustomCardWidget(
                            color: Colors.orange,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(left: 3.0, right: 10),
                                      child: Image.asset(
                                        alignment: Alignment.center,
                                        "assets/montaj-icon.png",
                                        height: 25,
                                        width: 25,
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          margin:
                                          const EdgeInsets.only(top: 15.0, right: 10),
                                          child: Text( "Bugünkü Görevler",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 15.0, bottom: 4),
                                          child: Text("${kanbanTakProvider.todayTaskCount}",
                                            style: TextStyle(
                                              fontSize: 24,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.16,
                          margin: EdgeInsets.all(3.0),
                          child: CustomCardWidget(
                            color: Colors.green,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(left: 3.0, right: 10),
                                      child: Image.asset(
                                        alignment: Alignment.center,
                                        "assets/chart.png",
                                        height: 25,
                                        width: 25,
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          margin:
                                          const EdgeInsets.only(top: 15.0, right: 10),
                                          child: Text( "Tamamlanan Projeler",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 15.0, bottom: 4),
                                          child: Text("${projectProvider.completedProjectsCount}",
                                            style: TextStyle(
                                              fontSize: 24,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ]
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child:  Card(
                margin: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    // Başlık
                    Container(
                      alignment: Alignment.center,
                      height: 40,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xff161f46),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      child: const Text(
                        "SON AKTİVİTELER",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // Aktivite Listesi
                    if (activityProvider.latestActivities.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          "Henüz aktivite bulunmamaktadır",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      ...activityProvider.latestActivities.map((activity) {
                        return _buildActivityItem(activity);
                      }).toList(),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
  Widget _buildActivityItem(Activity activity) {
    Color activityColor;
    switch (activity.color) {
      case 'green': activityColor = Colors.green; break;
      case 'blue': activityColor = Colors.blueAccent; break;
      case 'orange': activityColor = Colors.orange; break;
      case 'purple': activityColor = Colors.purple; break;
      case 'yellow': activityColor = Colors.yellow; break;
      case 'red': activityColor = Colors.red; break;
      default: activityColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.only(left: 7, right: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Zaman bilgisi
          SizedBox(
            width: 60,
            child: Text(
              activity.formattedTime,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Nokta/İkon
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: activityColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),

          // Aktivite detayları
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık ve kullanıcı
                Text(
                  '${activity.user} ${activity.title}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // Açıklama
                Text(
                  activity.description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${activity.formattedDate} ${activity.formattedHour}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/*Container(
          width: 280,
          color: Colors.white,
          margin: EdgeInsets.all(10),
          child: SfCalendar(
            view: CalendarView.month,
            showNavigationArrow: true,
            cellEndPadding: 5,
            allowDragAndDrop: true,
            allowAppointmentResize: true,
            headerHeight: 40,
            headerStyle: CalendarHeaderStyle(
                textAlign: TextAlign.center,
                backgroundColor: Color(0xFF1f1d27),
                textStyle: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.normal,
                    letterSpacing: 5,
                    color: Color(0xFFff5eaea),
                    fontWeight: FontWeight.w500)),
            viewHeaderHeight: 30,
            viewHeaderStyle: ViewHeaderStyle(
                backgroundColor: Colors.grey,
                dayTextStyle: TextStyle(
                    fontSize: 16,
                    color: Color(0xFFff5eaea),
                    fontWeight: FontWeight.w500),
                dateTextStyle: TextStyle(
                    fontSize: 22,
                    color: Color(0xFFff5eaea),
                    letterSpacing: 2,
                    fontWeight: FontWeight.w500)),
            monthViewSettings: MonthViewSettings(
                appointmentDisplayMode: MonthAppointmentDisplayMode.appointment
            ),
            appointmentTextStyle: TextStyle(
                fontSize: 25,
                color: Color(0xFFd89cf6),
                letterSpacing: 5,
                fontWeight: FontWeight.bold),
            // Add onTap callback
            onTap: (CalendarTapDetails details) {
              if (details.targetElement == CalendarElement.calendarCell) {
                // Get the tapped date
                DateTime tappedDate = details.date!;

                // Navigate to another page and pass the selected date
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskCalendarWidget(),
                  ),
                );
              }
            },
          )
          /*Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.only(left: 15.0, bottom: 15.0, top: 25),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.blue,
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Text(
                      "Yeni Proje Oluştur",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.black,
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.blue,
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Text(
                      "Yeni Teklif Gönder",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.black,
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.blue,
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Text(
                      "Yeni İş Emri Ver",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.black,
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.doc,
                      color: Colors.blue,
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Text(
                      "Rapor Al",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      width: 8.0,
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.black,
                    )
                  ],
                ),
              )
            ],
          )*/,
        ),*/
