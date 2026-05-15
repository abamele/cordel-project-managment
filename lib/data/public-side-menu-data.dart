import 'package:cordelprojectmanagement/models/menu-model.dart';
import 'package:flutter/cupertino.dart';

class PublicSideMenuData {
  final menu = <MenuModel>[
    MenuModel(iconData: CupertinoIcons.home, title: "Anasayfa"),
    MenuModel(
      iconData: CupertinoIcons.layers_alt_fill,
      title: "Projeler",
    ),
    MenuModel(iconData: CupertinoIcons.layers_alt_fill, title: "Teklifler"),
    MenuModel(iconData: CupertinoIcons.layers_alt_fill, title: "Görevler"),
    MenuModel(
      iconData: CupertinoIcons.layers_alt_fill,
      title: "Keşif Takvimi",
    ),
    MenuModel(
        iconData: CupertinoIcons.layers_alt_fill,
        title: "Montaj Ekibi / Bakım"),
    MenuModel(
        title: "Finans / Muhasebe",
        iconData: CupertinoIcons.layers_alt_fill,
        subMenuItems: [
          MenuModel(title: "Fatura & Ödemeler", pageIndex: 9),
          MenuModel(title: "Maliyet analizi raporları", pageIndex: 10),
          MenuModel(title: "Finansal raporlama", pageIndex: 11),
        ]),
    MenuModel(iconData: CupertinoIcons.layers_alt_fill, title: "Stok / Depo"),
    MenuModel(iconData: CupertinoIcons.layers_alt_fill, title: "Raporlar"),
    //MenuModel(iconData: CupertinoIcons.gear_alt_fill, title: "Yetkilendirme"),
    //MenuModel(iconData: CupertinoIcons.gear_alt_fill, title: "Ayarlar"),
    //MenuModel(iconData: CupertinoIcons.gear_alt_fill, title: "Çıkış Yap"),
  ];
}
