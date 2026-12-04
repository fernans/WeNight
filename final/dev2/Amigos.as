package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.net.navigateToURL;
	import flash.net.URLRequest;
	import flash.display.DisplayObject;
	import com.greensock.TweenNano;
	
	public class Amigos extends MovieClip {
		
		public var estado:Estado=null;
		public var amigoId:Number=NaN;
		public var refAmigo:Object=null;	
		private var foto:Loader=new Loader();
		private var mes:Date=null;
		
		public function Amigos() {
			stop();
			// constructor code
			//show(Estado.AMIGOS);
		}
		
		public function show(nuevoEstado:Estado=null, id:Number=NaN) {
			if ((nuevoEstado!=null && nuevoEstado!=estado) || (!isNaN(id) && id!=amigoId)) {
				if (!isNaN(id)) amigoId=id;	// amigo sobre el que mostrar info
				// cambiar de estado
				gotoEstado(nuevoEstado);
			}
			
			// mostrar elementos propios en barra superior
			if (estado==Estado.PROMOS) Global.main.topBar.mostrarOrdenar(amigosListaOrdenar);
			
			// actualizar/area
			Global.main.contentArea.resize();
		}
		
		private function gotoEstado(e:Estado=null) {
			if (e==null) return;
			estado=e;
			switch(e) {
				case Estado.AMIGOS:
					amigosLista();
					break;
				case Estado.AMIGOS_DETALLE:
					amigosDetalle();
					break;
				default: break;
			}
		}
		
		public function refresh() {
			gotoEstado(estado);
		}
		
		//-------------------------------------------------------------- Lista
		private var ordenOptions:Array=["ahora","distancia", "distancia", "alfa"];
		private var ordenCaptions=["Ahora","GPS", "Localidad","Alfabético"];
		private var orden:Number=0;
		
		
		private function amigosLista() {
			if (foto.parent==this) this.removeChild(foto);
			gotoAndStop("lista");
			// preparar picker
			///tOrdenar.text=ordenCaptions[orden];
			///bOrdenar.addEventListener(MouseEvent.CLICK, amigosListaOrdenar);
            // cargar lista de amigos
			amigosListaCargar();
		}
		
		
		private function amigosListaOrdenar(e:MouseEvent=null) {
			Global.picker(ordenCaptions,orden,amigosListaOrdenarPick);
		}
		private function amigosListaOrdenarPick(selectedIndex:Number=-1)
        {
			if (selectedIndex!=1 || Global.gps_on()) {
				orden=selectedIndex;
				///tOrdenar.text=ordenCaptions[orden];
				// recargar lista (nuevo orden)
				amigosListaCargar();
			}
		}
		
		private function amigosListaCargar() {
			// eliminar anteriores
			lista.removeChildren();
			var params:Object={usuario_id:Global.usuario.id, orden:ordenOptions[orden]};
			if (orden==2) {	// por ubicacion
				// entregar coordenadas de usuario (zona), ignorando gps (aunque lo tenga)
				params.gps_lat=Global.usuario.gps_lat;
				params.gps_lon=Global.usuario.gps_lon;
			} else {
				if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
					params.gps_lat=Global.gps_lat;
					params.gps_lon=Global.gps_lon;
				}
			}
			Global.request("amigos_lista.php", params, amigosListaResponse);
		}
		
		private function amigosListaResponse(response:Object) {
			for each(var amigo:Object in response.data) {
				trace("_____amigo");
				//Global.traceObject(amigo);
				if (amigo.esAmigo!=undefined && amigo.esAmigo>0) { // ignorar no-amigos (amigos facebook solo desde Buscar)
					var item:AmigosItem=new AmigosItem(amigo);
					item.y=lista.height;
					lista.addChild(item);
				}
			}
			Global.main.contentArea.resize();
		}
		
		
		//-------------------------------------------------------------- Detalle			
		private function amigosDetalle() {
			gotoAndStop("detalle");
			
			mes=new Date();
			// cargar info del amigo
			Global.request("amigos_detalle.php",{usuario_id:Global.usuario.id, amigo_id:this.amigoId}, amigosDetalleResponse);
		}
		
		private function amigosDetalleResponse(response:Object) {
			refAmigo=response;
			trace("_____amigo_detalle");
			//Global.traceObject(response);
			
			this.addChild(foto);
			
			if (response.usuario_nombre!=undefined) tNombre.text=response.usuario_nombre;
			if (response.usuario_estado!=undefined) tEstado.text=response.usuario_estado;
			if (response.numAmigos!=undefined && response.numAmigosComunes!=undefined) tAmigos.text=response.numAmigos+" Amigos ("+response.numAmigosComunes+" Comunes)";
			if (refAmigo.usuario_foto!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+refAmigo.usuario_foto));
			}
			bDejar.addEventListener(MouseEvent.CLICK, bDejarClick);
			tAmigos.addEventListener(MouseEvent.CLICK, selectFriend);
			
			// cargar eventos del amigo
			(calendario as Calendario).setCallbackCambioFecha(amigosDetalleEventosCambioFecha);
			(calendario as Calendario).setCallbackClickEvento(amigosDetalleEventosClick);
			amigosDetalleEventosCambioFecha(mes);
			
			Global.main.contentArea.resize(); // actualizar/area
		}
		
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
			foto.addEventListener(MouseEvent.CLICK, Global.ampliarFoto);
		}
		
		private function selectFriend(e:MouseEvent) {
			if (refAmigo!=null) {
				//Global.selectFriend(refAmigo.amigos);
				// ver TODOS SUS amigos (no solo los comunes conmigo)
				Global.main.gotoEstado(Estado.BUSCAR_SUBAMIGOS, amigoId);
			}
		}
		
		private function amigosDetalleEventosCambioFecha(nueva:Date) {
			// cargar eventos amigo nueva fecha
			mes=nueva;
			trace("cargando eventos mes: "+Global.meses[mes.month]);
			//Global.request("amigos_eventos.php", {usuario_id:Global.usuario.id, amigo_id:this.amigoId, fecha:Global.formatFecha(nueva)}, amigosDetalleEventosResponse);
			Global.request("usuario_eventos.php", {usuario_id:this.amigoId, fecha:Global.formatFecha(nueva)}, amigosDetalleEventosResponse);
		}
		
		private function amigosDetalleEventosResponse(response:Object) {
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
		

		private function amigosDetalleEventosClick(id:Number) {
			trace("click on evento_id: "+id);
			Global.main.gotoEstado(Estado.EVENTOS, id);
		}
		
		
		private function bDejarClick(e:MouseEvent=null) {
			Global.pickerDialog("¿Seguro que quieres dejar de ser su amigo?",["No", "Si"],bDejarConfirmado);
		}
		private function bDejarConfirmado(index:Number=0) {
			trace("Confirmado: "+index);
			if (index==1) {
				trace("dejar de ser amigo");
				Global.request("amigos_dejar.php",{usuario_id:Global.usuario.id, amigo_id:this.amigoId}, dejarDone);
			}
		}
		private function dejarDone(response:Object=null) {
			// volver a lista
			Global.main.gotoEstado(Estado.AMIGOS);
			// sin poder volver atras
			Global.main.topBar.ocultarAtras();
		}
		
		//---------------------------------------------------------------------------
		
	}
	
}
