import 'package:flutter/material.dart';

class FinanceReport extends StatelessWidget {
  const FinanceReport({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          padding: EdgeInsets.all(20),
          color: Colors.white,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'Bu sayfa Hazırlanıyor...',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.red),
                ),
                SizedBox(height: 8),
                Text(
                  'En kısa zamanda hazır olacaktır',
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                SizedBox(height: 16),
                Text(
                  'Daha fazla bilgi için yöneticinizle iletişime geçin',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ],
            ),
          ),
        )
    );
  }
}
