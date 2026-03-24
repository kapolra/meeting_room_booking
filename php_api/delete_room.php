<?php
include 'condb.php';
$id = $_POST['id'];

$sql = "DELETE FROM rooms WHERE id = ?";
$stmt = $conn->prepare($sql);
if($stmt->execute([$id])){
    echo json_encode(["status" => "success"]);
}
?>