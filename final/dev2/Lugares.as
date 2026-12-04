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
	import flash.events.IOErrorEvent;
	
	public class Lugares extends MovieClip {
		
		public var estado:Estado=null;	
		public var localId:Number=NaN;
		public var refLocal:Object=null;	
		private var foto:Loader=new Loader();
		private var mes:Date=null;
		
		public function Lugares() {
			stop();
			// constructor code
			//show(Estado.LUGARES);
		}
		
		public function show(nuevoEstado:Estado=null, id:Number=NaN) {
			if ((nuevoEstado!=null && nuevoEstado!=estado) || (!isNaN(id) && id!=localId)) {
				if (!isNaN(id)) localId=id;	// local sobre el que mostrar info
				// cambiar de estado
				gotoEstado(nuevoEstado);
			}
			
			// mostrar elementos propios en barra superior
			if (estado==Estado.LUGARES) Global.main.topBar.mostrarOrdenar(lugaresListaOrdenar);
			
			// actualizar/area
			Global.main.contentArea.resize();
		}
		
		private function gotoEstado(e:Estado=null) {
			if (e==null) return;
			estado=e;
			switch(e) {
				case Estado.LUGARES:
					lugaresLista();
					break;
				case Estado.LUGARES_DETALLE:
					lugaresDetalle();
					break;
				default: break;
			}
		}
		
		public function refresh() {
			gotoEstado(estado);
		}
		
		//-------------------------------------------------------------- Lista
		private var ordenOptions:Array=["ahora","distancia","distancia", "alfa","favoritos"];
		private var ordenCaptions=["Ahora","GPS", "Localidad","Alfabético","Favoritos"];
		private var orden:Number=0;
		
		
		private function lugaresLista() {
			if (foto.parent==this) this.removeChild(foto);
			gotoAndStop("lista");
			// preparar picker
			///tOrdenar.text=ordenCaptions[orden];
			//bOrdenar.addEventListener(MouseEvent.CLICK, lugaresListaOrdenar);
            // cargar lista de lugares
			lugaresListaCargar();
		}
		
		
		private function lugaresListaOrdenar(e:MouseEvent=null) {
			Global.picker(ordenCaptions,orden,lugaresListaOrdenarPick);
		}
		private function lugaresListaOrdenarPick(selectedIndex:Number=-1)
        {
			if (selectedIndex!=1 || Global.gps_on()) {
				orden=selectedIndex;
				///tOrdenar.text=ordenCaptions[orden];
				// recargar lista (nuevo orden)
				lugaresListaCargar();
			}
		}
		
		
		private function lugaresListaCargar() {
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
			Global.request("locales_lista.php", params, lugaresListaResponse);
		}
		
		private function lugaresListaResponse(response:Object) {
			for each(var local:Object in response.data) {
				trace("_____local");
				//Global.traceObject(local);
				var item:LugaresItem=new LugaresItem(local);
				item.y=lista.height;
				lista.addChild(item);
			}
			
			Global.main.contentArea.resize(); // actualizar/area
		}
		
		//-------------------------------------------------------------- Detalle (Lista Eventos por Calendario)			
		private function lugaresDetalle() {
			gotoAndStop("detalle");
			
			mes=new Date();
			// cargar info del local
			Global.request("locales_detalle.php",{usuario_id:Global.usuario.id, local_id:this.localId}, lugaresDetalleResponse);
		}
		
		private function lugaresDetalleResponse(response:Object) {
			refLocal=response;
			trace("_____local_detalle");
			//Global.traceObject(response);
			
			this.addChild(foto);
			
			if (response.local_nombre!=undefined) tNombre.text=response.local_nombre;
			if (response.local_direccion!=undefined) tDireccion.text=response.local_direccion;
			if (Global.gps_on(false)) {
				if (response.local_distancia!=undefined) tDistancia.text="Distancia "+Global.kmShow(response.local_distancia);
			} else {
				tDistancia.text="Distancia: GPS off";
			}
			if (response.totalFavorito!=undefined) tFavoritos.text=response.totalFavorito+" favoritos";
			if (response.amigosFavorito!=undefined) tAmigos.text="("+response.amigosFavorito+" amigos)";
			if (refLocal.local_gps_lon!=undefined && refLocal.local_gps_lat!=undefined) {
				bMapa.addEventListener(MouseEvent.CLICK, mostrarMapa);
			} else bMapa.visible=false;
			if (refLocal.local_logo!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+refLocal.local_logo));
			}
			if (response.local_info!=undefined) tInfo.text=response.local_info;

			if (response.localFavorito!=undefined && response.localFavorito>0) tFavorito.value=true;
			tFavorito.addEventListener(MouseEvent.CLICK, favoritoClick);
			tAmigos.addEventListener(MouseEvent.CLICK, selectFriend);
			
			// cargar eventos del local
			(calendario as Calendario).setCallbackCambioFecha(lugaresDetalleEventosCambioFecha);
			(calendario as Calendario).setCallbackClickEvento(lugaresDetalleEventosClick);
			lugaresDetalleEventosCambioFecha(mes);
			
			// cargar fotos del local
			cargarGaleria(response.fotos);
			
			Global.main.contentArea.resize(); // actualizar/area
		}
		
		private function lugaresDetalleEventosResponse(response:Object) {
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
		private function lugaresDetalleEventosCambioFecha(nueva:Date) {
			// cargar eventos local nueva fecha
			mes=nueva;
			trace("cargando eventos mes: "+Global.meses[mes.month]);
			Global.request("eventos_lista.php", {usuario_id:Global.usuario.id, local_id:this.localId, fecha:Global.formatFecha(nueva)}, lugaresDetalleEventosResponse);
		}
		
		private function selectFriend(e:MouseEvent) {
			if (refLocal!=null) {
				Global.selectFriend(refLocal.amigos);
			}
		}
		
		private function mostrarMapa(e:MouseEvent) {
			navigateToURL(new URLRequest(Global.toGoogleMaps(refLocal.local_gps_lon,refLocal.local_gps_lat)));
		}
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
			foto.addEventListener(MouseEvent.CLICK, Global.ampliarFoto);
		}
		
		private function favoritoClick(e:MouseEvent) {
			Global.request("locales_favorito.php",{usuario_id:Global.usuario.id,local_id:refLocal.local_id,favorito:tFavorito.value});
		}
		
		private var numFotosGaleria:Number=0;
		private function cargarGaleria(fotos:Array=null) {
			galeria.removeChildren();
			numFotosGaleria=0;
			for each (var f:Object in fotos) {
				var l:Loader=new Loader();
				l.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoGaleriaCargada);
				l.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, fotoGaleriaDescontar);
				numFotosGaleria++;
				trace("cargarGaleria: "+Global.serverImages+f.foto);
				l.load(new URLRequest(Global.serverImages+f.foto));
			}
		}
		
		private function fotoGaleriaCargada(e:Event) {
			if (this.estado!=Estado.LUGARES_DETALLE) return; // ignorar si me he ido
			var f:DisplayObject=(e.target as LoaderInfo).content;
			f.x=0;
			f.y=galeria.height;
			f.width=galeriaSize.width;
			f.scaleY=f.scaleX;
			galeria.addChild(f);
			trace("recibida foto: "+(e.target as LoaderInfo).url);
			fotoGaleriaDescontar();
		}
		private function fotoGaleriaDescontar(e:IOErrorEvent=null) {
			numFotosGaleria--;
			if (numFotosGaleria==0) TweenNano.delayedCall(0.5,fotoGaleriaFin); // actualizar/area
		}
		private function fotoGaleriaFin() {
			trace("Lugares Galeria Fin : Resize");
			Global.main.contentArea.resize();	// actualizar/area
		}

		private function lugaresDetalleEventosClick(id:Number) {
			trace("click on evento_id: "+id);
			Global.main.gotoEstado(Estado.EVENTOS, id);
		}
		
		//---------------------------------------------------------------------------
		
	}
	
}
