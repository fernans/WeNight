<?php

/*
if (isset($_GET['token']) ) $token=$_GET['token'];  
if (isset($_GET['timestamp']) ) $timestamp=$_GET['timestamp'];
if (isset($_GET['id']) ) $id=$_GET['id'];
if (isset($_GET['limit'])) $limit=$_GET['limit'];
//*/

if (isset($_POST['token']) ) $token=$_POST['token'];  
if (isset($_POST['timestamp']) ) $timestamp=$_POST['timestamp'];
if (isset($_POST['id']) ) $id=$_POST['id'];
if (isset($_POST['limit'])) $limit=$_POST['limit'];

if (!isset($limit)) $limit=10;


$result=new stdClass();	// objeto resultado del php
$result->status=0;		// estado de la consulta (0=error, 1=ok)
$mensajes=array();	// array de objetos (mensaje) de la consulta
if (isset($token)) {
	include '../connect.php';
	include '../access/fromToken.php';
	
	if ($cuenta!=-1 && $usuario!=-1) {
		//$timestamp=date("Y-m-d H:i:s");
		$sql="SELECT mensajes.id, usuario, datos.nombre, mensaje, nivel, timestamp, foto FROM mensajes, datos
							WHERE cuenta='$cuenta' AND nivel<='$nivel'";
		if (isset($timestamp)) $sql=$sql." AND timestamp<'$timestamp'";
		if (isset($id)) $sql=$sql." AND mensajes.id<'$id'";
		$sql=$sql." AND datos.id=usuario ORDER BY timestamp DESC, mensajes.id DESC LIMIT $limit";
		$result=mysqli_query($con, $sql);
		if (mysqli_num_rows($result)>0) {
			$row=mysqli_fetch_array($result);
			while ($row) {
				$men=new stdClass();	// objeto generico, para recoger los campos de cada registro obtenido
				$men->id=$row['id'];
				$men->usuario=$row['usuario'];
				$men->nombre=$row['nombre'];
				$men->mensaje=$row['mensaje'];
				$men->nivel=$row['nivel'];
				$men->timestamp=$row['timestamp'];
				$men->editable=(($nivel==2)?TRUE:FALSE);
				$men->propio=(($row['usuario']==$usuario)?TRUE:FALSE);
				$men->foto=(($row['foto']==1)?TRUE:FALSE);
				$mensajes[]=$men;				// añadir nuevo objeto al final del array
				$row=mysqli_fetch_array($result);	
			}
		}
		$result->mensajes=$mensajes;
		$result->status=1;
	}
}


print(json_encode($result));		// generará texto json tipo:    {"status":1, "mensajes":[ {"id":1, "usuario":"idUsuario", "nombre":"nombreUsuario", ...}, {}, {}, ... ]  }
?>
<?php include '../closeConnection.php'; ?>