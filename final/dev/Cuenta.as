package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.net.URLRequest;
	import flash.net.URLRequestMethod;
	import flash.net.navigateToURL;
	import flash.events.MouseEvent;
	import flash.text.TextField;
	import flash.text.TextFieldType;
	import flash.events.KeyboardEvent;
	import flash.events.SoftKeyboardEvent;
	import flash.ui.Keyboard;
	import flash.display.InteractiveObject;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	
	public class Cuenta extends MovieClip {
		
		public var estado:Estado=null;
		public var cuentaId:Number=NaN;
		public var refCuenta:Object=null;	
		private var foto:MovieClip=new MovieClip();
		private var fotoloader:Loader=new Loader();
		private var mes:Date=null;
		
		
		public function Cuenta() {
			stop();
			// constructor code
		}
		
		public function show(nuevoEstado:Estado=null, id:Number=NaN) {
			if (!isNaN(id)) cuentaId=id;	// cuenta sobre el que mostrar info
			if (nuevoEstado!=null && nuevoEstado!=estado) {
				// cambiar de estado
				gotoEstado(nuevoEstado);
			}
			// actualizar/area
			Global.main.contentArea.resize();
		}
		
		private function gotoEstado(e:Estado=null) {
			if (e==null) return;
			estado=e;
			switch(e) {
				case Estado.CUENTA:
					cuentaDetalle();
					break;
				case Estado.CUENTA_SOLICITUDES:
					cuentaSolicitudes();
					break;
				case Estado.CUENTA_PREFERENCIAS:
					cuentaPreferencias();
				default: break;
			}
		}
		
		public function refresh() {
			gotoEstado(estado);
		}
		
		//-------------------------------------------------------------------- DETALLE
		
		private function cuentaDetalle() {
			gotoAndStop("detalle");
			
			mes=new Date();
			// cargar info del usuario
			Global.request("usuario_detalle.php",{usuario_id:Global.usuario.id}, cuentaDetalleResponse);
			
			bNombre.addEventListener(MouseEvent.CLICK, cuentaEditarNombreClick);
			bEstado.addEventListener(MouseEvent.CLICK, cuentaEditarEstadoClick);
			bFoto.addEventListener(MouseEvent.CLICK, cuentaEditarFotoClick);
		}
		
		private function cuentaDetalleResponse(response:Object) {
			refCuenta=response;
			trace("_____cuenta_detalle");
			//Global.traceObject(response);
			
			this.addChild(foto);
			
			if (response.usuario_nombre!=undefined) {
				tNombre.text=response.usuario_nombre;
				if (response.usuario_nombre!=Global.usuario.nombre) {
					Global.usuario.nombre=response.usuario_nombre;
				}
			}
			if (response.usuario_estado!=undefined) {
				tEstado.text=response.usuario_estado;
				if (response.usuario_estado!=Global.usuario.estado) {
					Global.usuario.estado=response.usuario_estado;
				}
			}
			if (response.numAmigos!=undefined) {
				tAmigos.text=response.numAmigos+" Amigos";
				if (response.numAmigos!=Global.usuario.numAmigos) {
					Global.usuario.numAmigos=response.numAmigos;
				}
			}
			if (response.usuario_foto!=undefined) {
				foto.removeChildren();
				fotoloader.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				fotoloader.load(new URLRequest(Global.serverImages+response.usuario_foto));
				foto.addChild(fotoloader);
				if (response.usuario_foto!=Global.usuario.foto) {
					Global.usuario.foto=response.usuario_foto;
				}
			}
			
			Global.usuario.save();
			
			// cargar lista de posibles estados
			Global.request("estados.php", {usuario_id:Global.usuario.id}, estadosListaCargada);
		}

		private var estadosLista:Array=new Array();
		private function estadosListaCargada(response:Object) {
			estadosLista=new Array(); // vacia anterior lista
			if (response.status==1 && response.data!=undefined) {
				for each (var e:Object in response.data) {
					if (e.estado==null) e.estado="";	// convierto null a espacio vacio
					estadosLista.push(e.estado);	// si es null, se meterá un null
				}
			}
			
			// cargar eventos del usuario
			(calendario as Calendario).setCallbackCambioFecha(cuentaDetalleEventosCambioFecha);
			(calendario as Calendario).setCallbackClickEvento(cuentaDetalleEventosClick);
			cuentaDetalleEventosCambioFecha(mes);
			
			Global.main.contentArea.resize(); // actualizar/area
		}
		
		private function fotoCargada(e:Event=null) {
			trace("=> fotoCargada");
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
			foto.addEventListener(MouseEvent.CLICK, Global.ampliarFoto);
		}
		
		private function cuentaDetalleEventosCambioFecha(nueva:Date) {
			// cargar eventos usuario nueva fecha
			mes=nueva;
			trace("cargando eventos mes: "+Global.meses[mes.month]);
			Global.request("usuario_eventos.php", {usuario_id:Global.usuario.id, fecha:Global.formatFecha(nueva)}, cuentaDetalleEventosResponse);
		}
		
		private function cuentaDetalleEventosResponse(response:Object) {
			var eventos:Array=new Array();
			if (response.data!=undefined) {
				for each (var o:Object in response.data) {
					o.dia=(Global.parseFecha(o.evento_fecha).date);
					o.id=o.evento_id;
					o.titulo=o.evento_titulo;
					eventos.push(o);
				}
			}
			(calendario as Calendario).show(mes,eventos);
		}
		

		private function cuentaDetalleEventosClick(id:Number) {
			trace("click on evento_id: "+id);
			Global.main.gotoEstado(Estado.EVENTOS, id);
		}


		private function cuentaEditarNombreClick(e:MouseEvent=null) {
			tNombre.type=TextFieldType.INPUT;
			tNombre.selectable=true;
			tNombre.maxChars=50;
			//tNombre.addEventListener(KeyboardEvent.KEY_UP, cuentaEditarNombreDone);
			tNombre.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, cuentaEditarNombreDone);
			stage.focus=tNombre;
			tNombre.requestSoftKeyboard();
		}
		private function cuentaEditarNombreDone(e:Event=null) {
			trace("done nombre");
			tNombre.selectable=false;
			tNombre.type=TextFieldType.DYNAMIC;
			//tNombre.removeEventListener(KeyboardEvent.KEY_UP, cuentaEditarNombreDone);
			tNombre.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, cuentaEditarNombreDone);
			Global.usuario.nombre=tNombre.text;
			Global.usuario.save();
			Global.request("usuario_guardar.php", {usuario_id:Global.usuario.id, usuario_nombre:Global.usuario.nombre});
		}
		
		private function cuentaEditarEstadoClick(e:MouseEvent=null) {
			Global.picker(estadosLista,estadosLista.indexOf(Global.usuario.estado),cuentaEditarEstadoDone);
			/*
			tEstado.type=TextFieldType.INPUT;
			tEstado.maxChars=200;
			tEstado.selectable=true;
			tEstado.multiline=false;
			//tEstado.addEventListener(KeyboardEvent.KEY_UP, cuentaEditarEstadoDone);
			tEstado.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, cuentaEditarEstadoDone);
			stage.focus=tEstado;
			tEstado.requestSoftKeyboard();
			//*/
		}
		private function cuentaEditarEstadoDone(selectedIndex:Number=-1) {
		//private function cuentaEditarEstadoDone(e:Event=null) {
			trace("done estado");
			
			if (selectedIndex<0) return; // picker cancelado
			tEstado.text=Global.usuario.estado=estadosLista[selectedIndex];
			
			/*
			tEstado.multiline=true;
			tEstado.selectable=false;
			tEstado.type=TextFieldType.DYNAMIC;
			//tEstado.removeEventListener(KeyboardEvent.KEY_UP, cuentaEditarEstadoDone);
			tEstado.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, cuentaEditarEstadoDone);
			Global.usuario.estado=tEstado.text;
			//*/
			Global.usuario.save();
			Global.request("usuario_guardar.php", {usuario_id:Global.usuario.id, usuario_estado:Global.usuario.estado});
		}

		
		private function cuentaEditarFotoClick(e:MouseEvent=null) {
			Global.cameraBrowse(cuentaFotoSeleccionada, 640,480);
		}
		private function cuentaFotoSeleccionada(bmd:BitmapData=null) {
			// recibe bitmap data, ya girado y escalado
			if (bmd!=null) {
				foto.removeChildren();
				var	userFoto:Bitmap=new Bitmap(bmd.clone(),"auto",true);
				userFoto.smoothing=true;
				foto.addChild(userFoto);
				fotoCargada();
				// enviamos la foto de perfil
				Global.requestFoto("usuario_guardarFoto.php", {usuario_id:Global.usuario.id}, userFoto.bitmapData);
			}
		}
		
		//-------------------------------------------------------------------- SOLICITUDES
		
		private function cuentaSolicitudes() {
			if (foto.parent==this) this.removeChild(foto);
			gotoAndStop("solicitudes");
			
			// cargar solicitudes del usuario
			lista.removeChildren();
			Global.request("solicitudes_lista.php", {usuario_id:Global.usuario.id}, cuentaSolicitudesResponse);
		}
		
		private function cuentaSolicitudesResponse(response:Object) {
			for each(var usuario:Object in response.data) {
				trace("_____solicitud");
				//Global.traceObject(usuario);
				var item:SolicitudItem=new SolicitudItem(usuario);
				item.invitando(false);	// estamos viendo solicitudes a nosotros (no invitando)
				item.y=lista.height;
				lista.addChild(item);
			}
			Global.main.contentArea.resize();
		}
		
		
		
		
		//------------------------------------------------------------------------------------ PREFERENCIAS
		
		private function cuentaPreferencias() {
			if (foto.parent==this) this.removeChild(foto);
			gotoAndStop("preferencias");
				
			if (!isNaN(Global.usuario.genero) && Global.usuario.genero>0) tGenero.text=generoCaptions[Global.usuario.genero-1];
			if (Global.usuario.fecha!=null) tFecha.text=Global.usuario.fecha;
			if (Global.usuario.localidadText!=null) tLocalidad.text=Global.usuario.localidadText;
			if (Global.usuario.email!=null) tMail.text=Global.usuario.email;
			tIntervalo.text=Global.preIntervalo.toString()+" horas";
			
			tMail.selectable=false;
			tMail.type=TextFieldType.DYNAMIC;
			// para usuarios desde mail
			if (Global.usuario.redsocial_tipo==0) {
				// no permitir que se cambie el mail (es el identificador)
				tMail.removeEventListener(MouseEvent.CLICK, preferenciasEditarMailClick);
				tMail.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, preferenciasEditarMailDone);
			} else {
				tMail.type=TextFieldType.INPUT;
				tMail.selectable=true;
				tMail.maxChars=50;
				tMail.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, preferenciasEditarMailDone);
				//tMail.addEventListener(MouseEvent.CLICK, preferenciasEditarMailClick);
			}
			bGenero.addEventListener(MouseEvent.CLICK, bGeneroClick);
			bFecha.addEventListener(MouseEvent.CLICK, bFechaClick);
			bLocalidad.addEventListener(MouseEvent.CLICK, bLocalidadClick);
			bIntervalo.addEventListener(MouseEvent.CLICK, bIntervaloClick);
			
			bCerrar.addEventListener(MouseEvent.CLICK, bCerrarClick);
			bAdmin.addEventListener(MouseEvent.CLICK, bAdminClick);
			
			//rellenar las Localidades disponibles
			Global.request("zonas.php",{usuario_id:Global.usuario.id},preferenciasLocalidadesLista);
		}
		
		// email
		private function preferenciasEditarMailClick(e:MouseEvent=null) {
			trace("enter mail");
			tMail.type=TextFieldType.INPUT;
			tMail.selectable=true;
			tMail.maxChars=50;
			//tMail.addEventListener(KeyboardEvent.KEY_UP, preferenciasEditarMailDone);
			stage.focus=tMail;
			tMail.requestSoftKeyboard();
			tMail.addEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, preferenciasEditarMailDone);
		}
		private function preferenciasEditarMailDone(e:Event=null) {
			trace("done email");
			//tMail.selectable=false;
			//tMail.type=TextFieldType.DYNAMIC;
			//tMail.removeEventListener(KeyboardEvent.KEY_UP, preferenciasEditarMailDone);
			tMail.removeEventListener(SoftKeyboardEvent.SOFT_KEYBOARD_DEACTIVATE, preferenciasEditarMailDone);
			Global.usuario.email=tMail.text;
			Global.usuario.save();
			Global.request("usuario_guardar.php", {usuario_id:Global.usuario.id, usuario_email:Global.usuario.email});
		}
		
		// genero
		private var generoCaptions=["Hombre","Mujer"];
		private function bGeneroClick(e:MouseEvent=null) {
			//var v:TextInput;
			Global.picker(generoCaptions,Global.usuario.genero-1,generoPick);
		}
		private function generoPick(selectedIndex:Number=-1)
        {
			if (!isNaN(selectedIndex) && selectedIndex>-1) {
				tGenero.text=generoCaptions[selectedIndex];
				// guardar info usuario
				Global.usuario.genero=selectedIndex+1;
				Global.usuario.save();
				Global.request("usuario_guardar.php",{usuario_id:Global.usuario.id, usuario_genero:Global.usuario.genero});
			}
		}
		
		// fecha (nacimiento)
		private function bFechaClick(e:MouseEvent=null) {
			Global.pickerDate(Global.parseFecha(Global.usuario.fecha), fechaPick);
		}
		private function fechaPick(fecha:Date=null) {
			if (fecha!=null) {
				if (!Global.fechaMayorDeEdad(fecha)) {
					Global.mensajes.alerta("La Fecha de Nacimiento no es correcta\nDebes ser mayor de edad");
					return;
				}
				tFecha.text=Global.formatFecha(fecha);
				// guardar info usuario
				Global.usuario.fecha=Global.formatFecha(fecha);
				Global.usuario.save();
				Global.request("usuario_guardar.php",{usuario_id:Global.usuario.id, usuario_fecha:Global.usuario.fecha});
			}
		}
		
		// localidad
		private var localidadItem:Number=0;
		private var localidadOptions:Array=new Array(); //[02600,28000,46900];
		private var localidadCaptions:Array=new Array(); //["Albacete","Madrid","Valencia"];
		private var localidadGps:Array=new Array();	// {gps_lon, gps_lat}...
		private function preferenciasLocalidadesLista(response:Object) {
			trace("Preferencias : Localidades");
			localidadOptions=new Array(); 
			localidadCaptions=new Array();
			localidadGps=new Array();
			if (response!=null && response.data!=null) {
				for each (var l:Object in response.data) {
					localidadOptions.push(l.id);
					localidadCaptions.push(l.nombre);
					localidadGps.push({gps_lon:l.gps_lon, gps_lat:l.gps_lat});
					//trace("   "+l.id+" = "+l.nombre+"  ("+l.gps_lon+", "+l.gps_lat+")");
					if (l.id==Global.usuario.localidad) {
						localidadItem=(localidadOptions.length-1);
					}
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
				tLocalidad.text=localidadCaptions[selectedIndex];
				// guardar info usuario
				Global.usuario.localidad=localidadOptions[selectedIndex];
				Global.usuario.localidadText=localidadCaptions[selectedIndex];
				var gps:Object=localidadGps[selectedIndex];
				Global.usuario.gps_lat=gps.gps_lat;
				Global.usuario.gps_lon=gps.gps_lon;
				Global.usuario.save();
				Global.request("usuario_guardar.php",{usuario_id:Global.usuario.id, usuario_zonaId:Global.usuario.localidad});
			}
		}
		
		// intervalo
		private var intervaloOptions=[1,6,12];
		private var intervaloCaptions=["1 hora","6 horas", "12 horas"];
		private function bIntervaloClick(e:MouseEvent=null) {
			Global.picker(intervaloCaptions,intervaloOptions.indexOf(Global.preIntervalo),intervaloPick);
		}
		private function intervaloPick(selectedIndex:Number=-1)
        {
			if (!isNaN(selectedIndex) && selectedIndex>-1) {
				tIntervalo.text=intervaloCaptions[selectedIndex];
				// guardar info prefrencias (local store)
				Global.autoRefreshInit(intervaloOptions[selectedIndex]);
			}
		}
		
		private function bCerrarClick(e:MouseEvent=null) {
			Global.main.topBar.cerrarSesion();
		}
		
		private function bAdminClick(e:MouseEvent=null) {
			var request:URLRequest = new URLRequest("mailto:XXX-XXX-XXX (private email)"+"?subject=weNightApp user "+Global.usuario.id); // +"&body=User ");
			request.method = URLRequestMethod.POST;			
			navigateToURL(request, "_blank"); 
		}
		
		//---------------------------------------------------------------------------
		
	}
	
}
