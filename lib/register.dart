import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  
  // สร้าง Controller ให้ครบ
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  

  // URL ของคุณ (ตรวจสอบให้ตรงกับโฟลเดอร์ในเครื่อง)
  final String baseUrl = "http://localhost/meeting_room_booking/php_api/";

  Future<void> registerUser() async {
    // 1. ตรวจสอบความถูกต้องของ Form ก่อน
    if (_formKey.currentState!.validate()) {
      try {
        final response = await http.post(
          Uri.parse("${baseUrl}regis_user.php"),
          body: {
            "username": _userController.text,
            "password": _passController.text,
            "fullname": _nameController.text,
            
          },
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          if (data['status'] == 'success') {
            // สมัครสำเร็จ: แสดงข้อความและกลับหน้า Login
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("สมัครสมาชิกสำเร็จ")),
            );
            Navigator.pop(context); 
          } else {
            // สมัครไม่สำเร็จ: แจ้งเตือน (เช่น User ซ้ำ) แต่ไม่เปลี่ยนหน้า
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data['message'])),
            );
          }
        }
      } catch (e) {
        // กรณีเชื่อมต่อ Server ไม่ได้
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("สมัครสมาชิก")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey, // ห้ามลืมใส่ Key ตรงนี้
          child: Column(
            children: [
              TextFormField(
                controller: _userController,
                decoration: const InputDecoration(labelText: "Username"),
                validator: (value) => value!.isEmpty ? "กรุณากรอก Username" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
                validator: (value) => value!.length < 4 ? "รหัสผ่านสั้นเกินไป" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "ชื่อ-นามสกุล"),
                validator: (value) => value!.isEmpty ? "กรุณากรอกชื่อ" : null,
              ),
              const SizedBox(height: 15),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: registerUser, // เรียกใช้ฟังก์ชันที่นี่
                  child: const Text("ยืนยันการสมัคร"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}