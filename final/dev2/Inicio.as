package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.text.TextField;
	import flash.text.TextFieldType;
	import fl.controls.TextInput;
	import flash.display.BitmapData;
	import flash.display.Bitmap;
	import com.greensock.TweenNano;
	
	public class Inicio extends MovieClip {
		
		public function Inicio() {
			// constructor code
			trace("Inicio creado");
			stop();
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event) {
			trace("Inicio mostrar");
			
			if (userFoto!=null && userFoto.parent!=null) userFoto.parent.removeChild(userFoto);
			
			bAcepto.addEventListener(MouseEvent.CLICK, bAceptoClick);
			bFacebook.addEventListener(MouseEvent.CLICK, bFacebookClick);
			bMail.addEventListener(MouseEvent.CLICK, bMailClick);
			
			Global.main.topBar.mostrarCompleta(false);
			
			//bDebug.addEventListener(MouseEvent.CLICK, function(e:Event){identificarUsuarioFbCallback({id:"blabla"})});
			bDebug.addEventListener(MouseEvent.CLICK, function(e:Event){identificarUsuarioFbCallback({id:"idusredsoc018"})});			
			
			// leer y comprobar si tenemos sesion pre-iniciada
			if (Global.usuario==null) {
				trace("leyendo usuario...");
				Global.usuario=null;
				Global.usuario=Usuario.load();
				trace("usuario = "+Global.usuario);
			}
			if (Global.usuario!=null) {
				// sesion ya iniciada
				trace("sesion recordada para:");
				trace(" id:"+Global.usuario.id);
				trace(" name: "+Global.usuario.nombre);
				trace(" red("+Global.usuario.redsocial_tipo+") id("+Global.usuario.redsocial_id+")");
				TweenNano.delayedCall(0.1,identificacionCompleta);
			}
		}
		
		private function bAceptoClick(e:MouseEvent) {
			cAcepto.clicked(e);
		}
		
		private function bMailClick(e:MouseEvent) {
			if (!cAcepto.value) {
				// mostrar mensaje y fin
				Global.mensajes.alerta("Debe aceptar las condiciones de uso");
				return;
			} else {
				registroMail();
			}
		}
		
		private function bFacebookClick(e:MouseEvent) {
			if (!cAcepto.value) {
				// mostrar mensaje y fin
				Global.mensajes.alerta("Debe aceptar las condiciones de uso");
				return;
			} else {
				Global.mensajes.alerta("Identificando...");
				if (Global.facebook!=null) {
					if (Global.facebook.isSessionOpen) {
						// usar datos de la sesion actual
						trace("Identificar :: pre-LOGGED");
						identificarFbGetId();
					} else {
						trace("Identificar :: iniciar session");
						Global.facebook.openSessionWithReadPermissions(Global.READ_PERMISSIONS, identificarFbCallback);
						trace("Identificar :: iniciar session - tras haber llamado a Facebook");
					}
				}
			}
		}
		
		private function identificarFbCallback($success:Boolean, $userCancelled:Boolean, $error:String = null):void
		{
			if($success)
			{
				trace("Identificar :: LOGGED OK");
				//extend post permissions
				Global.facebook.reauthorizeSessionWithPublishPermissions(Global.POST_PERMISSIONS);
				identificarFbGetId();
			} else {
				Global.mensajes.ocultar();
				trace("Identificar :: Login NOT-OK");
				trace("  userCancelled: "+$userCancelled);
				trace("  error: "+$error);
				Global.mensajes.alerta("Error identificando por Facebook");
				//Global.mensajes.alerta("Fb Error: "+$error);
				// p5x0my/q3cR30kBA2rzo5no9Uas <== hash
			}
		}
		
		
		private function identificarFbGetId() {
			Global.mensajes.espera();
			Global.facebook.requestWithGraphPath("/me", null, "GET",identificarUsuarioFbCallback);
		}
		private function identificarUsuarioFbCallback($data:Object):void
		{
			//trace("handler_requesetWithGraphPath:", JSON.stringify($data));
			trace("FbId: "+$data.id);
			//Global.mensajes.alerta("FbId: "+$data.id);
			
			// guardar datos como usuario
			Global.usuario=new Usuario();
			Global.usuario.id=NaN;	// tendremos id propio (crear usuario en bbdd) cuando nos rellene la pagina de registro
			Global.usuario.redsocial_id=$data.id;
			Global.usuario.redsocial_tipo=Global.facebook_tiporedsocial; //1=facebook 2=twitter;
			if ($data.name!=undefined) Global.usuario.nombre=$data.name;
			//if ($data.hometown!=undefined) Global.usuario.localidad=$data.hometown.name;
			if ($data.email!=undefined) Global.usuario.email=$data.email;
			Global.usuario.save();
			
			
			// buscar si el usuario facebook ya está registrado
			Global.request("usuario_identificar.php", {id_redsocial:Global.usuario.redsocial_id, tipo_redsocial:Global.usuario.redsocial_tipo},identificarResponse,error);
		}

		private function identificarResponse(response:Object=null) {
			trace("Inicio Identificar Response:");
			Global.traceObject(response);
			if (response.status==1 && response.usuario_id!=undefined) {
				// usuario identificado (ya registrado)
				Global.usuario.id=response.usuario_id;
				Global.usuario.save();
				identificacionCorrecta();
			} else {
				// usuario no identificado (registrar nuevo)
				registro();
			}
		}
		
		private function error() {
			Global.mensajes.alerta("ERROR COMUNICANDO");
		}
		
		// -------------------------------------------------------------------- nuevo registro (mail)
		

		
		private function registroMail() {
			this.gotoAndStop("mail");
			
			Global.main.contentArea.resize();
			
			trace("Inicio Mail");
			if (userFoto!=null) {
				if (userFoto.parent!=null) {
					userFoto.parent.removeChild(userFoto);
				}
				if (userFoto.bitmapData!=null) {
					userFoto.bitmapData.dispose();
					userFoto.bitmapData=null;
				}
			}	
			userFoto=null;
			
			
			tMail.text="";
			tPass.text="";
			
			bEntrar.addEventListener(MouseEvent.CLICK, bMailEntrarClick);
			bNuevo.addEventListener(MouseEvent.CLICK, bMailNuevoClick);
			bRecordar.addEventListener(MouseEvent.CLICK, bMailRecordarClick);
			
			// mostrar atras, para ir a inicio (para cambiar modo de acceso)
			Global.main.lastEstado=Estado.INICIO;
			Global.main.topBar.mostrarAtras();
			Global.main.topBar.mostrarCompleta(false);
		}
		
		private function bMailRecordarClick(e:Event=null) {
			trace("Inicio Mail : Recordar");
			if (tMail.text=="") {
				Global.mensajes.alerta("Introduce tu dirección de e-mail");
				return;
			}
			Global.request("usuario_recordar_email.php",{usuario_email:tMail.text},mailRecordarDone,errorMail);
		}
		private function mailRecordarDone(response:Object=null) {
			Global.mensajes.alerta("Se te enviará un e-mail con los datos de acceso.");
		}
		
		private function bMailNuevoClick(e:Event=null) {
			trace("Inicio Mail : Nuevo");
			if (tMail.text=="") {
				Global.mensajes.alerta("Introduce tu dirección de e-mail");
				return;
			}
			if (!comprobarPass(tPass.text)) {
				Global.mensajes.alerta("Contraseña no valida.\nDebe tener al menos 6 carácteres\ny combinar números y letras.");
				return;
			}
			trace("password valida");
			Global.request("usuario_nuevo_email.php",{usuario_email:tMail.text, usuario_pass:tPass.text},mailNuevoDone,errorMail);
		}
		private function mailNuevoDone(response:Object=null) {
			Global.mensajes.alerta("Se te enviará un e-mail de bienvienida.\nConfirma tu identidad para poder acceder.");
		}

		private function comprobarPass(p:String="") {
			if (p==null) return false;
			/*
			^(?=.{6})(?=(.*\d){1})(?=(.*[A-Za-z]){1}).*$
				^ anchor
				(?=.{6}) look ahead for at least 6 characters
				(?=(.*\d){2}) look ahead for at least 1 digits in any order
				(?=(.*[A-Za-z]){2}) look ahead for at least 1 letters in any order
				.*$ catch everything to the end if passed previous conditions
			//*/
			var pw:RegExp = /^(?=.{6})(?=(.*\d){1})(?=(.*[A-Za-z]){1}).*$/;
			return(pw.test(p));
		}
		
		private function errorMail(r:Object=null) {
			Global.mensajes.alerta("Ha ocurrido un Error.\nIntentalo de nuevo mas tarde.");
		}
		
		private function bMailEntrarClick(e:Event=null) {
			stage.focus=null;	// para que se esconda el teclado
			trace("Inicio Mail : Entrar");
			if (tMail.text=="") {
				Global.mensajes.alerta("Introduce tu dirección de e-mail");
				return;
			}
			if (tPass.text=="") {
				Global.mensajes.alerta("Introduce tu dirección Contraseña");
				return;
			}
			Global.request("usuario_identificar_email.php",{usuario_email:tMail.text, usuario_pass:tPass.text},mailEntrarDone,errorMail);
		}
		private function mailEntrarDone(response:Object=null) {
			//Global.traceObject(response);
			if (response.status==1 && response.usuario_id!=undefined) {
				// usuario identificado (ya registrado)
				Global.usuario=new Usuario();
				Global.usuario.email=tMail.text;
				Global.usuario.redsocial_tipo=Global.email_tiporedsocial;	// mail
				Global.usuario.redsocial_id=Global.usuario.email;
				Global.usuario.id=response.usuario_id;
				Global.usuario.save();
				// comprobar si tiene los datos ya rellenos
				//registro();
				//identificacionCorrecta();
				Global.request("usuario_detalle.php",{usuario_id:Global.usuario.id},identificacionDetalleResponse,errorMail);
			} else {
				// usuario no identificado
				Global.mensajes.alerta("Dirección de e-mail o Contraseña no validas");
			}
		}
		
		
		// -------------------------------------------------------------------- registro (nuevo usuario)
		
		private var localidadId:Number=NaN;
		private var localidadItem:Number=0;
		private var generoId:Number=1;
		private var fechaId:Date=new Date();
		private var userFoto:Bitmap=null;
		
		private function registro() {
			this.gotoAndStop("registro");
			
			Global.main.contentArea.resize();
			
			trace("Inicio Registro");
			bAcepto.addEventListener(MouseEvent.CLICK, bRegistroAceptoClick);
			bMayorEdad.addEventListener(MouseEvent.CLICK, bRegistroMayorEdadClick);
			
			// entrando por Facebook, estamos creando usuario nuevo
				// mostrar atras, para ir a inicio y anular usuario nuevo por facebook (y para cambiar modo de acceso)
			// entrando por Mail, es la primera entrada y aun no tiene todos los datos
				// mostrar atras, para ir a inicio, anular identificacion (y para cambiar modo de acceso)				
			Global.main.lastEstado=Estado.INICIO;
			Global.main.topBar.mostrarAtras();
			Global.main.topBar.mostrarCompleta(false);

			
			if (userFoto!=null) {
				if (userFoto.parent!=null) {
					userFoto.parent.removeChild(userFoto);
				}
				if (userFoto.bitmapData!=null) {
					userFoto.bitmapData.dispose();
					userFoto.bitmapData=null;
				}
			}	
			userFoto=null;
			
			tNombre.text="";
			if (Global.usuario.nombre!=null) tNombre.text=Global.usuario.nombre;
			tMail.text="";
			tMail.type=TextFieldType.INPUT;;
			if (Global.usuario.email!=null) tMail.text=Global.usuario.email;
			tGenero.text="";
			tFecha.text="";
			tLocalidad.text="";
			
			// para usuarios desde mail
			if (Global.usuario.redsocial_tipo==0) {
				tMail.text=Global.usuario.email;
				tMail.type=TextFieldType.DYNAMIC;;	// no permitir que se cambi el mail (es el identificador)
			}
			
			bGenero.addEventListener(MouseEvent.CLICK, bGeneroClick);
			bFecha.addEventListener(MouseEvent.CLICK, bFechaClick);
			bLocalidad.addEventListener(MouseEvent.CLICK, bLocalidadClick);
			bFoto.addEventListener(MouseEvent.CLICK, bFotoClick);
			
			//rellenar las Localidades disponibles
			Global.request("zonas.php",{usuario_id:Global.usuario.id},registroLocalidadesLista);
		}
		
		// genero
		private var generoCaptions=["Hombre","Mujer"];
		private function bGeneroClick(e:MouseEvent=null) {
			//var v:TextInput;
			Global.picker(generoCaptions,generoId-1,generoPick);
		}
		private function generoPick(selectedIndex:Number=-1)
        {
			if (!isNaN(selectedIndex) && selectedIndex>-1) {
				generoId=selectedIndex+1;
				tGenero.text=generoCaptions[selectedIndex];
			}
		}
		
		// fecha (nacimiento)
		private function bFechaClick(e:MouseEvent=null) {
			Global.pickerDate(fechaId, fechaPick);
		}
		private function fechaPick(fecha:Date=null) {
			if (fecha!=null) {
				fechaId=fecha;
				tFecha.text=Global.formatFecha(fecha);
			}
		}
		
		// localidad
		private var localidadOptions:Array=new Array(); //[02600,28000,46900];
		private var localidadCaptions:Array=new Array(); //["Albacete","Madrid","Valencia"];
		private var localidadGps:Array=new Array();	// {gps_lon, gps_lat}...
		private function registroLocalidadesLista(response:Object) {
			trace("Registro : Localidades");
			// vaciar datos antiguos
			localidadOptions=new Array(); 
			localidadCaptions=new Array();
			localidadGps=new Array();
			if (response!=null && response.data!=null) {
				for each (var l:Object in response.data) {
					localidadOptions.push(l.id);
					localidadCaptions.push(l.nombre);
					localidadGps.push({gps_lon:l.gps_lon, gps_lat:l.gps_lat});
					//trace("   "+l.id+" = "+l.nombre+"  ("+l.gps_lon+", "+l.gps_lat+")");
				}
			}
		}
		private function bLocalidadClick(e:MouseEvent=null) {
			Global.picker(localidadCaptions,localidadItem,localidadPick);
		}
		private function localidadPick(selectedIndex:Number=-1)
        {
			if (!isNaN(selectedIndex) && selectedIndex>-1) {
				localidadItem=selectedIndex;
				localidadId=localidadOptions[selectedIndex];
				tLocalidad.text=localidadCaptions[selectedIndex];
			}
		}
		
		
		private function bRegistroMayorEdadClick(e:MouseEvent) {
			cMayorEdad.clicked(e);
		}
		
		
		private function bRegistroAceptoClick(e:MouseEvent) {
			// comprobar (mayor de edad marcado)
			if (!cMayorEdad.value) {
				// mostrar mensaje y fin
				Global.mensajes.alerta("Debe ser mayor de edad");
				return;
			} else {
				// comprobamos "explicitamente" que la fecha sea mayor de edad
				if (tFecha.text!="" && !Global.fechaMayorDeEdad(fechaId)) {
					Global.mensajes.alerta("La Fecha de Nacimiento no es correcta\nDebes ser mayor de edad");
					return;
				}
				
				// comprobamos datos (deben estar todos rellenos)
				// obligados: nombre, mail, genero, fecha, localidad, foto
				if (tNombre.text!="" && tMail.text!="" && tGenero.text!="" && tFecha.text!="" && tLocalidad.text!="" && !isNaN(localidadId) ) { // && userFoto!=null && userFoto.bitmapData!=null) {
					Global.usuario.nombre=tNombre.text;
					Global.usuario.email=tMail.text;
					Global.usuario.genero=generoId;
					Global.usuario.fecha=tFecha.text;
					Global.usuario.localidad=localidadId;
					Global.usuario.localidadText=tLocalidad.text;
					var gps:Object=localidadGps[localidadItem];
					Global.usuario.gps_lat=gps.gps_lat;
					Global.usuario.gps_lon=gps.gps_lon;
					Global.mensajes.alerta("Registrando...");
					
					// para usuarios desde mail
					if (Global.usuario.redsocial_tipo==Global.email_tiporedsocial) {
						// el id ya existe (ya lo tenemos)
						// simplemente, guardar los datos
						registroNuevo({usuario_id:Global.usuario.id});	//continuar como si el nuevo id fuese el que ya tenia
					} else {
						// crear nuevo usuario (recibir nuevo id)
						Global.request("usuario_nuevo.php", {id_redsocial:Global.usuario.redsocial_id, tipo_redsocial:Global.usuario.redsocial_tipo, usuario_nombre:Global.usuario.nombre}, registroNuevo, error);
					}
				} else {
					var mensa:String="Debe rellenar todos los datos.";
					if (tNombre.text=="") mensa+="\nFalta Nombre";
					else if (tMail.text=="") mensa+="\nFalta e-mail";
					else if (tGenero.text=="") mensa+="\nFalta Genero";
					else if (tFecha.text=="") mensa+="\nFlata Fecha Nacimiento";
					else if (tLocalidad.text=="") mensa+="\nFalta Localidad";
					else if (userFoto==null || userFoto.bitmapData==null) mensa+="\nFalta una Foto";
					Global.mensajes.alerta(mensa);
					return;
				}
			}
		}
		
		
		private function registroNuevo(response:Object=null) {
			trace("Registro Nuevo Response");
			//Global.traceObject(response);
			if (response.usuario_id!=undefined) {
				Global.usuario.id=response.usuario_id;
				Global.usuario.save();
				// creado el usuario (id) nuevo
				// enviamos los datos de registro
				// obligados: nombre, genero, fecha, localidad, foto
				Global.request("usuario_guardar.php", {usuario_id:Global.usuario.id, usuario_nombre:Global.usuario.nombre, usuario_email:Global.usuario.email, usuario_genero:Global.usuario.genero, usuario_fecha:Global.usuario.fecha, usuario_zonaId:Global.usuario.localidad}, registroDatosGuardados, error);
			} else error();
		}
		private function registroDatosGuardados(response:Object=null) {
			trace("Datos Guardados");
			if (response.status==1) { // datos guardados
				// publicar frase en Facebook
				if (Global.usuario.redsocial_tipo==Global.facebook_tiporedsocial && Global.facebook!=null && Global.facebook.isSessionOpen) {
					// marcar como usuario con app instalada
					trace("  facebook AppInstall");
					Global.facebook.publishInstall(Global.APP_ID);
					//Global.facebook.dialog("method",{});
					var params:Object=new Object();
					params.message="Ya tengo weNight!!";
					params.link="www.wenightapp.com";
					params.name="weNight App";
					trace("  facebook feed");
					Global.facebook.requestWithGraphPath("/me/feed", params, "POST");
					//params.method="feed";
					//Global.facebook.dialog("feed", params);
				} else trace("no facebook publish");
				
				if (userFoto!=null && userFoto.bitmapData!=null) {
					trace("con foto");
					// enviamos la foto de perfil
					Global.requestFoto("usuario_guardarFoto.php", {usuario_id:Global.usuario.id}, userFoto.bitmapData, registroFotoGuardada, error);
				} else {
					trace("sin foto");
					// terminamos registro, sin subir la foto
					identificacionCompleta(); // podemos entrar
				}
			} else error();
		}
		private function registroFotoGuardada(response:Object=null) {
			trace("Foto Guardada");
			// Global.traceObject(response);
			if (response.status==1) { // foto Guardada
				// podemos entrar
				identificacionCompleta();
			} else error();
		}
		
		// -- registro FOTO
		
		private function bFotoClick(e:MouseEvent) {
			Global.cameraBrowse(registroFotoSeleccionada, 640,480);
		}

		private function registroFotoSeleccionada(bmd:BitmapData=null) {
			// recibe bitmap data, ya girado y escalado
			trace("Registro : Foto seleccionada recibida: "+bmd);
			if (bmd!=null) {
				if (userFoto==null) {
					userFoto=new Bitmap(bmd.clone(),"auto",true);
					this.addChild(userFoto);
				} else {
					userFoto.bitmapData=bmd.clone();
				}
				userFoto.smoothing=true;
				registroFotoAjustar();
			}
		}
		
		private function registroFotoAjustar(e:Event=null) {
			trace("Registro : ajustar foto");	
			// ajusta primero al ancho
			userFoto.width=fotoSize.width;
			userFoto.scaleY=userFoto.scaleX;
			// ...y si no cabe (se sale de alto)
			if (userFoto.height>fotoSize.height) {
				// ajustar al alto
				userFoto.height=fotoSize.height;
				userFoto.scaleX=userFoto.scaleY;
			}
			// centrar
			userFoto.x=fotoSize.x+(fotoSize.width-userFoto.width)*0.5;
			userFoto.y=fotoSize.y+(fotoSize.height-userFoto.height)*0.5;
		}
		
		
		// ---------------------------------------------------------- Datos de Identificacion Correctos
		
		private function identificacionCorrecta() {
			// recibir los detalles del usuario
			// cargar info del usuario
			Global.request("usuario_detalle.php",{usuario_id:Global.usuario.id}, identificacionDetalleResponse);
		}
		private function identificacionDetalleResponse(response:Object) {
			trace("_____usuario_detalle");
			//Global.traceObject(response);
			
			if (response.usuario_nombre!=undefined) {
				Global.usuario.nombre=response.usuario_nombre;
			}
			if (response.usuario_estado!=undefined) {
				Global.usuario.estado=response.usuario_estado;
			}
			if (response.usuario_foto!=undefined) {
				Global.usuario.foto=response.usuario_foto;
			}
			if (response.usuario_fecha!=undefined) {
				Global.usuario.fecha=response.usuario_fecha;
			}
			if (response.usuario_zona_id!=undefined) {
				Global.usuario.localidad=response.usuario_zona_id;
			}
			if (response.usuario_zona!=undefined) {
				Global.usuario.localidadText=response.usuario_zona;
			}
			if (response.usuario_gps_lon!=undefined) {
				Global.usuario.gps_lon=response.usuario_gps_lon;
			}
			if (response.usuario_gps_lat!=undefined) {
				Global.usuario.gps_lat=response.usuario_gps_lat;
			}
			if (response.usuario_genero!=undefined) {
				Global.usuario.genero=response.usuario_genero;
			}
			if (response.numAmigos!=undefined) {
				Global.usuario.numAmigos=response.numAmigos;
			}		
			if (response.usuario_email!=undefined) {
				Global.usuario.email=response.usuario_email;
			}
			
			Global.usuario.save();

			if (Global.usuario.redsocial_tipo==Global.email_tiporedsocial) {
				// comprobar si tiene relleno: nombre, mail, genero, fecha, ubicacion
				if (Global.usuario.nombre!=null && Global.usuario.email!=null && !isNaN(Global.usuario.genero) && (Global.usuario.genero>0) && Global.usuario.fecha!=null && Global.usuario.localidadText!=null) {
					// todo correcto, podemos entrar
					identificacionCompleta();
				} else {
					// faltan datos... ir al panel de registro
					registro();
				}
			} else {
				// todo correcto, podemos entrar
				identificacionCompleta();
			}
		}
		
		// --------------------------------------------------------------------- Identificacion Completa
		
		private function identificacionCompleta() {
			Global.mensajes.ocultar();
			// saltar directamente a "Amigos" (o LandingPage)
			Global.main.InicioFin();
		}

	}
	
}
