import 'package:flutter/material.dart';
import 'homepage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'booking_page.dart';
import 'booking_list.dart';
import 'room_page.dart'; // สำหรับหน้าเพิ่มห้อง
import 'edit_room.dart'; // สำหรับหน้าแก้ไขห้อง

//////////////////////////////////////////////////////////////
// API URL
//////////////////////////////////////////////////////////////

const String baseUrl = "http://localhost/meeting_room_booking/php_api/";

//////////////////////////////////////////////////////////////
// ROOM LIST PAGE
//////////////////////////////////////////////////////////////

class RoomList extends StatefulWidget {
  final String name;

  const RoomList({super.key, required this.name});

  @override
  State<RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<RoomList> {
  List rooms = [];
  List filteredRooms = [];
  bool isLoading = true;

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchRooms();
  }

  ////////////////////////////////////////////////////////////
  // FETCH ROOMS
  ////////////////////////////////////////////////////////////

  Future<void> fetchRooms() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http.get(Uri.parse("${baseUrl}get_rooms.php"));

      if (response.statusCode == 200) {
        setState(() {
          rooms = json.decode(response.body);
          filteredRooms = rooms;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching rooms: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // DELETE ROOM
  ////////////////////////////////////////////////////////////

  Future<void> deleteRoom(String id) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}delete_room.php"),
        body: {"id": id},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("ลบห้องประชุมเรียบร้อยแล้ว")),
          );
          fetchRooms(); // โหลดข้อมูลใหม่หลังจากลบ
        }
      }
    } catch (e) {
      print("Error deleting room: $e");
    }
  }

  ////////////////////////////////////////////////////////////
  // SEARCH ROOM
  ////////////////////////////////////////////////////////////

  void searchRoom(String keyword) {
    final results = rooms.where((room) {
      final name = room['room_name'].toString().toLowerCase();
      return name.contains(keyword.toLowerCase());
    }).toList();

    setState(() {
      filteredRooms = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meeting Room Booking"),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text("Welcome ${widget.name}"),
            ),
          ),
          IconButton(
              icon: const Icon(Icons.list_alt),
              tooltip: "ดูการจองทั้งหมด",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingList(),
                  ),
                );
              }),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: "ออกจากระบบ",
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const homepage2(),
                ),
                (route) => false,
              );
            },
          )
        ],
      ),

      ////////////////////////////////////////////////////////
      // BODY
      ////////////////////////////////////////////////////////

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "ค้นหาห้องประชุม...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: searchRoom,
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: fetchRooms,
                    child: filteredRooms.isEmpty
                        ? const Center(child: Text("ไม่พบข้อมูลห้อง"))
                        : ListView.builder(
                            itemCount: filteredRooms.length,
                            itemBuilder: (context, index) {
                              final room = filteredRooms[index];
                              String imageUrl =
                                  "${baseUrl}images/${room['image'] ?? ''}";

                              return Card(
                                margin: const EdgeInsets.all(10),
                                elevation: 3,
                                child: ListTile(
                                  isThreeLine: true,
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      imageUrl,
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.meeting_room, size: 50),
                                    ),
                                  ),
                                  title: Text(
                                    room['room_name'] ?? "",
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Capacity: ${room['capacity']} คน"),
                                      Text("Location: ${room['location']}"),
                                    ],
                                  ),
                                  trailing: Wrap(
                                    spacing: 2,
                                    children: [
                                      // ปุ่มจอง
                                      IconButton(
                                        icon: const Icon(Icons.calendar_month, color: Colors.green),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => BookingPage(room: room, userName: widget.name),
                                            ),
                                          );
                                        },
                                      ),
                                      // ปุ่มแก้ไข
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => EditRoom(room: room),
                                            ),
                                          ).then((_) => fetchRooms());
                                        },
                                      ),
                                      // ปุ่มลบ
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text("ยืนยันการลบ"),
                                              content: Text("คุณต้องการลบห้อง ${room['room_name']} ใช่หรือไม่?"),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context),
                                                  child: const Text("ยกเลิก"),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    deleteRoom(room['id'].toString());
                                                  },
                                                  child: const Text("ลบ", style: TextStyle(color: Colors.red)),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),

      ////////////////////////////////////////////////////////
      // FLOATING ACTION BUTTON (ปุ่มเพิ่มห้องประชุม)
      ////////////////////////////////////////////////////////

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RoomPage()),
          ).then((value) => fetchRooms()); // กลับมาหน้าเดิมให้ Refresh ข้อมูล
        },
        label: const Text("เพิ่มห้องประชุม"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.green,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}