import 'package:flutter/material.dart';
import 'package:unigreen/pages/profile/qrcodes/qrcodepage.dart';
import 'package:unigreen/pages/profile/qrcodes/scannerpage.dart'; // Add this for camera scanning

class QrTabPage extends StatefulWidget {
  @override
  _QrTabPageState createState() => _QrTabPageState();
}

class _QrTabPageState extends State<QrTabPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'QR Code Page',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF011526),
        elevation: 0, // Removes shadow
        iconTheme: const IconThemeData(color: Colors.white), // <-- this sets back arrow color
        bottom: TabBar(
          tabAlignment: TabAlignment.center,
          labelPadding: const EdgeInsets.symmetric(horizontal: 30.0),
          controller: _tabController,
          dividerColor: Colors.transparent,
          isScrollable: true,
          labelColor: Colors.greenAccent,
          unselectedLabelColor: Colors.white,
          indicator: const UnderlineTabIndicator(
            borderSide: BorderSide(width: 3.0, color: Colors.greenAccent),
            insets: EdgeInsets.symmetric(horizontal: 10.0),
          ),
          tabs: const [
            Tab(text: 'Show QR Code'),
            Tab(text: 'Scan QR Code'),
          ],
        ),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF011526),
              Color(0xFF012E40),
              Color(0xFF025959),
              Color(0xFF02735E),
              Color(0xFF038C65),
            ],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            // Page 1: Show QR Code
            QRDisplayPage(),
            // Page 2: Scan QR Code
            QRScannerPage()          ],
        ),
      ),
    );
  }
}
