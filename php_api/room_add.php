<?php
header('Content-Type: application/json');
include 'condb.php';

// รับค่าจาก $_POST
$id = $_POST['id'];
$room_name = $_POST['room_name'];
$capacity = $_POST['capacity'];
$location = $_POST['location'];

// ตรวจสอบว่ามีการอัปโหลดรูปภาพใหม่มาหรือไม่
if (isset($_FILES['image']) && $_FILES['image']['error'] == 0) {
    
    // 1. ดึงชื่อรูปภาพเก่าจากฐานข้อมูลเพื่อเอาไปลบทิ้ง
    $sql_old = "SELECT image FROM rooms WHERE id = ?";
    $stmt_old = $conn->prepare($sql_old);
    $stmt_old->execute([$id]);
    $old_image = $stmt_old->fetchColumn();

    // ลบไฟล์รูปเก่า (ถ้ามีไฟล์อยู่จริง)
    if ($old_image && file_exists("images/" . $old_image)) {
        unlink("images/" . $old_image);
    }

    // 2. จัดการรูปภาพใหม่
    $ext = pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION);
    $new_filename = "room_" . time() . "." . $ext; // ตั้งชื่อใหม่กันชื่อซ้ำ
    $target_path = "images/" . $new_filename;

    if (move_uploaded_file($_FILES['image']['tmp_name'], $target_path)) {
        // อัปเดตข้อมูลพร้อมชื่อรูปภาพใหม่
        $sql = "UPDATE rooms SET room_name=?, capacity=?, location=?, image=? WHERE id=?";
        $stmt = $conn->prepare($sql);
        $result = $stmt->execute([$room_name, $capacity, $location, $new_filename, $id]);
    } else {
        echo json_encode(["status" => "error", "message" => "Upload failed"]);
        exit;
    }
} else {
    // กรณีไม่มีการแก้ไขรูปภาพ (อัปเดตเฉพาะข้อความ)
    $sql = "UPDATE rooms SET room_name=?, capacity=?, location=? WHERE id=?";
    $stmt = $conn->prepare($sql);
    $result = $stmt->execute([$room_name, $capacity, $location, $id]);
}

if ($result) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "message" => "Database update failed"]);
}
?>