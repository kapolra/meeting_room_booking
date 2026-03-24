<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include 'condb.php'; // ใช้ไฟล์เชื่อมต่อฐานข้อมูลที่มีอยู่แล้ว

$username = $_POST['username'];
$password = $_POST['password']; // แนะนำให้ใช้ password_hash() เพื่อความปลอดภัยในระบบจริง
$fullname = $_POST['fullname'];


try {
    // ตรวจสอบก่อนว่ามี Username นี้ในระบบหรือยัง
    $check = $conn->prepare("SELECT username FROM users WHERE username = ?");
    $check->execute([$username]);
    
    if ($check->rowCount() > 0) {
        echo json_encode(["status" => "error", "message" => "Username นี้ถูกใช้งานแล้ว"]);
    } else {
        $sql = "INSERT INTO users (username, password, name,, role) 
                VALUES (:username, :passname, :name, , 'user')";
        $stmt = $conn->prepare($sql);
        $result = $stmt->execute([
            ':user' => $username,
            ':pass' => $password,
            ':name' => $fullname,
    
        ]);

        if ($result) {
            echo json_encode(["status" => "success", "message" => "สมัครสมาชิกสำเร็จ"]);
        } else {
            echo json_encode(["status" => "error", "message" => "เกิดข้อผิดพลาดในการบันทึกข้อมูล"]);
        }
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>