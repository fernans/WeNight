<?php
if (isset($GLOBALS["HTTP_RAW_POST_DATA"])) {
	// post raw, separada por "_s_" : 0=image, 1=query_params
	$parts=explode("__s__", $GLOBALS["HTTP_RAW_POST_DATA"]);
	$image=$parts[0];
	parse_str($parts[1]);
	
	// guardar imagen
	$fp = fopen("archivo.jpg", 'wb' );
	fwrite( $fp, $image );
	fclose( $fp );		
}
?>
