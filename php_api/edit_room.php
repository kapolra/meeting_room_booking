<?php
include 'condb.php';
$id = $_POST['id'];
$room_name = $_POST['room_name'];
$capacity = $_POST['capacity'];
$location = $_POST['location'];

$sql = "UPDATE rooms SET room_name=?, capacity=?, location=? WHERE id=?";
$stmt = $conn->prepare($sql);
if($stmt->execute([$room_name, $capacity, $location, $id])){
    echo json_encode(["status" => "success"]);
}
?>