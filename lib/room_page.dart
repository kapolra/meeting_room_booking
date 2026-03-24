import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart'; // สำหรับเช็ค kIsWeb
import 'dart:typed_data'; // สำหรับเก็บข้อมูล Bytes ของรูปภาพ

class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  Uint8List? _webImage; // ตัวแปรเก็บข้อมูลรูปภาพสำหรับ Web
  final ImagePicker _picker = ImagePicker();

  // ฟังก์ชันเลือกรูปภาพ
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var f = await image.readAsBytes();
      setState(() {
        _webImage = f;
      });
    }
  }

  // ฟังก์ชันส่งข้อมูลไปยัง PHP
  Future<void> addRoom() async {
    if (_formKey.currentState!.validate()) {
      if (_webImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("กรุณาเลือกรูปภาพก่อนบันทึก")),
        );
        return;
      }

      // ใช้ MultipartRequest เพื่อส่งข้อมูลแบบ Form-Data และไฟล์
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("http://localhost/meeting_room_booking/php_api/room_add.php"),
      );

      // ใส่ข้อมูล Text
      request.fields['room_name'] = _nameController.text;
      request.fields['capacity'] = _capacityController.text;
      request.fields['location'] = _locationController.text;

      // ใส่ไฟล์รูปภาพ (ส่งเป็น Bytes)
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        _webImage!,
        filename: 'room_image.jpg',
      ));

      try {
        var streamedResponse = await request.send();
        var response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['status'] == 'success') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("เพิ่มห้องประชุมสำเร็จ")),
            );
            Navigator.pop(context); // กลับไปหน้ารายการห้อง
          } else {
            print("Error: ${data['message']}");
          }
        }
      } catch (e) {
        print("Exception: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เพิ่มห้องประชุมใหม่")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ส่วนแสดงรูปภาพและปุ่มเลือกรูป
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: _webImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.memory(_webImage!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_search, size: 60, color: Colors.grey),
                            Text("คลิกเพื่อเลือกรูปภาพจากคอมพิวเตอร์"),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "ชื่อห้องประชุม",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.meeting_room),
                ),
                validator: (value) => value!.isEmpty ? "กรุณากรอกชื่อห้อง" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(
                  labelText: "ความจุ (จำนวนคน)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? "กรุณากรอกความจุ" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: "สถานที่ตั้ง / ชั้น",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) => value!.isEmpty ? "กรุณากรอกสถานที่" : null,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: addRoom,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("บันทึกข้อมูลห้องประชุม", style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}