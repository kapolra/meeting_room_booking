import 'package:flutter/material.dart';
import 'room_list.dart'; // ตรวจสอบชื่อไฟล์ให้ตรง
import 'booking_list.dart';
import 'homepage.dart'; // หน้า login เดิม

class MainNavigation extends StatefulWidget {
  final String name;
  const MainNavigation({super.key, required this.name});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0; // เก็บเลขหน้าปัจจุบัน

  @override
  Widget build(BuildContext context) {
    // รายการหน้าที่จะแสดงในแต่ละเมนู
    final List<Widget> _pages = [
      // หน้า 0: หน้าแรก (Dashboard)
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.home, size: 100, color: Colors.blue),
            Text("สวัสดีคุณ ${widget.name}", style: const TextStyle(fontSize: 24)),
            const Text("ยินดีต้อนรับสู่ระบบจองห้องประชุม"),
          ],
        ),
      ),
      // หน้า 1: Page 1 (จองห้องประชุม)
      RoomList(name: widget.name),
      // หน้า 2: Page 2 (รายการจองทั้งหมด)
      const BookingList(),
    ];

    return Scaffold(
      // --- เมนูแถบข้าง (Drawer) ---
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.name),
              accountEmail: const Text('user@example.com'),
              currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('หน้าแรก'),
              onTap: () {
                setState(() => _currentIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.meeting_room),
              title: const Text('จองห้องประชุม'),
              onTap: () {
                setState(() => _currentIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('รายการจอง'),
              onTap: () {
                setState(() => _currentIndex = 2);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: const Text('ออกจากระบบ'),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const homepage2()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),

      // --- เนื้อหาหน้าจอ ---
      body: _pages[_currentIndex],

      // --- เมนูแถบด้านล่าง ---
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หน้าแรก'),
          BottomNavigationBarItem(icon: Icon(Icons.meeting_room), label: 'Page 1'),
          BottomNavigationBarItem(icon: Icon(Icons.pages), label: 'Page 2'),
        ],
      ),
    );
  }
}