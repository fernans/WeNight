<?php

function fetch_with_type($result) {
	$fields=mysqli_fetch_fields($result);
	$values=mysqli_fetch_array($result);
	if (!$fields || !$values) return FALSE;

	$output=array();
	foreach ($fields as $field) {
		// echo $field->name.' = type '.$field->type.'<br>';
		$value=$values[$field->name];
		if (!is_null($value)) {
			switch($field->type) {
				case 1:	// boolean
					settype($value, "bool");
					$value=boolval($value);
					$value=($value==1);
					break;
				case 3: // number
					settype($value, "float");
					$value=floatval($value);
					$value=$value+0;
					break;
				case 10: // data
					// la dejamos como cadena de texto, formato SQL
					break;
				default: break;
			}
		}
		$output[$field->name]=$value;
	}
	// echo '----- -----<br>';
	return $output;
}






	$con=mysqli_connect("XXX-XXX-XXX","XXX-XXX-XXX",null,"XXX-XXX-XXX") /* database credential */;
	// Check connection
	if (mysqli_connect_errno())
  	{
  		echo '{"status":-1}';
		exit;
  	}

	$query="SELECT * FROM test";
	$result = mysqli_query($con, $query);
	if (mysqli_num_rows($result)>0) {
		$filas=array();
		while($row=fetch_with_type($result)) {
		//  while($row=mysqli_fetch_array($result)) {
			$fila=new stdClass();

			$fila->number=$row['number'];
			$fila->text=$row['text'];
			$fila->boolean=$row['boolean'];
			$fila->date=$row['date'];

			$filas[]=$fila;
		}
		mysqli_free_result($result);
		echo json_encode($filas);
	}

	mysqli_close($con);
?>