import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditRoom extends StatefulWidget {
  final Map room; // รับข้อมูลห้องที่จะแก้ไขมาจากหน้า list
  const EditRoom({super.key, required this.room});

  @override
  State<EditRoom> createState() => _EditRoomState();
}

class _EditRoomState extends State<EditRoom> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers สำหรับช่องกรอกข้อมูล โดยดึงค่าเริ่มต้นจาก widget.room
  late TextEditingController _nameController;
  late TextEditingController _capacityController;
  late TextEditingController _locationController;

  File? _image; // เก็บไฟล์รูปใหม่ที่เลือก
  final picker = ImagePicker();
  bool _isUploading = false;

  // URL ของ API (ปรับให้ตรงกับเครื่องของคุณ)
  final String uploadUrl = "http://localhost/meeting_room_booking/php_api/edit_room.php";
  final String imageUrlPath = "http://localhost/meeting_room_booking/php_api/images/";

  @override
  void initState() {
    super.initState();
    // กำหนดค่าเริ่มต้นให้กับ Controller จากข้อมูลเดิมที่มีอยู่
    _nameController = TextEditingController(text: widget.room['room_name'].toString());
    _capacityController = TextEditingController(text: widget.room['capacity'].toString());
    _locationController = TextEditingController(text: widget.room['location'].toString());
  }

  // ฟังก์ชันเลือกรูปจาก Gallery
  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
  }

  // ฟังก์ชันส่งข้อมูลไปแก้ไขใน Database
  Future<void> updateRoom() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isUploading = true;
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      
      // ส่งข้อมูล Text
      request.fields['id'] = widget.room['id'].toString();
      request.fields['room_name'] = _nameController.text;
      request.fields['capacity'] = _capacityController.text;
      request.fields['location'] = _locationController.text;

      // ถ้ามีการเลือกรูปภาพใหม่ ให้แนบไฟล์ไปด้วย
      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("แก้ไขข้อมูลเรียบร้อยแล้ว")),
          );
          Navigator.pop(context, true); // กลับหน้า List พร้อมส่งค่า true เพื่อบอกให้ refresh
        } else {
          throw Exception(data['message'] ?? "เกิดข้อผิดพลาด");
        }
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("แก้ไขข้อมูลห้องประชุม"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ส่วนแสดงรูปภาพ (รูปใหม่ หรือ รูปเดิม)
              GestureDetector(
                onTap: getImage,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: _image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(_image!, fit: BoxFit.cover),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            imageUrlPath + widget.room['image'],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              const Text("แตะที่รูปเพื่อเปลี่ยนรูปภาพใหม่"),
              const SizedBox(height: 20),

              // ช่องกรอกชื่อห้อง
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

              // ช่องกรอกความจุ
              TextFormField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "ความจุ (จำนวนคน)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (value) => value!.isEmpty ? "กรุณากรอกความจุ" : null,
              ),
              const SizedBox(height: 15),

              // ช่องกรอกสถานที่
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: "สถานที่/ชั้น",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) => value!.isEmpty ? "กรุณากรอกสถานที่" : null,
              ),
              const SizedBox(height: 30),

              // ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : updateRoom,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isUploading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("บันทึกการแก้ไข", style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}