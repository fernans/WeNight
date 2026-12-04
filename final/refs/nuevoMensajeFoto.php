<?php
$status=0;
if (isset($GLOBALS["HTTP_RAW_POST_DATA"])) {
	// post raw, separada por "__s__" : 0=image, 1=query_params
	$parts=explode("__s__", $GLOBALS["HTTP_RAW_POST_DATA"]);	// genera array con cada parte
	$image=$parts[0];		// 1a parte es la imgen en binario
	parse_str($parts[1]);	// convertir 2a parte (parametros en formato url) a variables
	
	if (isset($token)) {		// comprobar que se tiene token de acceso
		include '../connect.php';		// abrir conexion a bbdd
		include '../access/fromToken.php';	// leer id de usuario y permisos, segun token de acceso
		
		if ($cuenta!=-1 && $usuario!=-1) {	
			if (!isset($publico)) $publico=$nivel;	// por defecto - nivel del usuario
			if ($publico>$nivel) $publico=$nivle; // no exceder nivel del usuario (un invitado solo puede crear publicos)

			// crear mensaje
			mysqli_query($con, "INSERT INTO mensajes (cuenta, usuario, nivel, foto) VALUES ('$cuenta','$usuario', '$publico','1')");
			if (mysqli_affected_rows($con)>0) {	// insercion correcta
				$lastid=mysqli_insert_id($con);	// obtener ID de ultima insercion realizada
				if ($lastid>0) {
					$bytes=sizeof($image);	// tamaño de datos binarios (foto)
					$mensaje="mensajefoto_".$lastid;  // crear nombre unico (basado en id registro en bbdd)
					// GUARDAR IMAGEN
					$fp = fopen( "../fotos/".$mensaje.".jpg", 'wb' );
					fwrite( $fp, $image );
					fclose( $fp );
				
					$status=1;
				}
			}
		}
	} 
	
}

print('{"status":'.$status.'}');
?>
<?php include '../closeConnection.php'; ?>
