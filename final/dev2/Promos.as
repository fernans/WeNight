package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.net.navigateToURL;
	import flash.net.URLRequest;
	import flash.display.DisplayObject;
	
	public class Promos extends MovieClip {
		
		public var estado:Estado=null;
		private var promoId:Number=NaN;
		public var refPromo:Object=null;	
		private var foto:Loader=new Loader();
		
		public function Promos() {
			stop();
			// constructor code
			//show(Estado.PROMOS);
		}
		
		public function show(nuevoEstado:Estado=null, id:Number=NaN) {
			if ((nuevoEstado!=null && nuevoEstado!=estado) || (!isNaN(id) && id!=promoId)) {
				if (!isNaN(id)) promoId=id;	// evento sobre el que mostrar info
				// cambiar de estado
				gotoEstado(nuevoEstado);
			}
			
			// mostrar elementos propios en barra superior
			if (estado==Estado.PROMOS) Global.main.topBar.mostrarOrdenar(promosListaOrdenar);
			
			// actualizar/area
			Global.main.contentArea.resize();
		}
		
		private function gotoEstado(e:Estado=null, setOnMain:Boolean=true) {
			if (e==null) return;
			estado=e;
			if (setOnMain) Global.main.setEstado(e);
			switch(e) {
				case Estado.PROMOS:
					promosLista();
					break;
				case Estado.PROMOS_DETALLE:
					promosDetalle();
					break;
				default: break;
			}
		}
		
		public function refresh() {
			gotoEstado(estado, false);
		}
		
		//-------------------------------------------------------------- Lista
		private var ordenOptions:Array=["ahora","distancia", "distancia","alfa"];
		private var ordenCaptions=["Ahora","GPS", "Localidad","Alfabético"];
		private var orden:Number=0;
		
		
		private function promosLista() {
			if (foto.parent==this) this.removeChild(foto);
			gotoAndStop("lista");
			// preparar picker
			///tOrdenar.text=ordenCaptions[orden];
			///bOrdenar.addEventListener(MouseEvent.CLICK, promosListaOrdenar);
            // cargar lista de lugares
			promosListaCargar();
		}
		
		
		private function promosListaOrdenar(e:MouseEvent=null) {
			Global.picker(ordenCaptions,orden,promosListaOrdenarPick);
		}
		private function promosListaOrdenarPick(selectedIndex:Number=-1)
        {
			if (selectedIndex!=1 || Global.gps_on()) {
				orden=selectedIndex;
				///tOrdenar.text=ordenCaptions[orden];
				// recargar lista (nuevo orden)
				promosListaCargar();
			}
		}
		
		
		private function promosListaCargar() {
			// eliminar anteriores
			lista.removeChildren();
			var params:Object={usuario_id:Global.usuario.id, orden:ordenOptions[orden]};
			if (orden==2) {	// por ubicacion
				// entregar coordenadas de usuario (zona), ignorando gps (aunque lo tenga)
				params.gps_lat=Global.usuario.gps_lat;
				params.gps_lon=Global.usuario.gps_lon;
			} else {
				if (!isNaN(Global.gps_lon) && !isNaN(Global.gps_lat)) {
					params.gps_lat=Global.gps_lat;
					params.gps_lon=Global.gps_lon;
				}
			}
			Global.request("promos_lista.php", params, promosListaResponse);
		}
		
		private function promosListaResponse(response:Object) {
			for each(var promo:Object in response.data) {
				trace("_____promo");
				//Global.traceObject(promo);
				var item:PromosItem=new PromosItem(promo);
				item.y=lista.height;
				lista.addChild(item);
			}
			
			Global.main.contentArea.resize(); // actualizar/area
		}

		//-------------------------------------------------------------- Detalle
		private function promosDetalle() {
			gotoAndStop("detalle");
			// vaciar/recargar imagen promo-qr
			qr.removeChildren();
			var l:Loader=new Loader();
			qr.addChild(l);
			l.load(new URLRequest(Global.serverQR));
			
			var params:Object={usuario_id:Global.usuario.id, promo_id:this.promoId};
			if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
				params.gps_lat=Global.gps_lat;
				params.gps_lon=Global.gps_lon;
			}
			// cargar info del evento
			Global.request("promos_detalle.php", params, promosDetalleResponse);
		}
		private function promosDetalleResponse(response:Object) {
			refPromo=response;
			trace("_____promo_detalle");
			//Global.traceObject(response);	
			
			this.addChild(foto);
			
			if (response.local_nombre!=undefined) tNombre.text=response.local_nombre;
			if (response.local_direccion!=undefined) tDireccion.text=response.local_direccion;
			if (refPromo.promo_fecha_ini!=undefined) tFechaIni.text=Global.showFecha(Global.parseFecha(refPromo.promo_fecha_ini));
			if (Global.gps_on(false)) {
				if (response.local_distancia!=undefined) tDistancia.text="Distancia "+Global.kmShow(response.local_distancia);
			} else {
				tDistancia.text="Distancia: GPS off";
			}
			if (refPromo.promo_titulo!=undefined) tTitulo.text=refPromo.promo_titulo;
			if (refPromo.promo_info!=undefined) tDescripcion.text=refPromo.promo_info;
			if (refPromo.promo_disponibles!=undefined) tQuedan.text="Quedan "+refPromo.promo_disponibles;
			if (refPromo.local_gps_lon!=undefined && refPromo.local_gps_lat!=undefined) {
				bMapa.addEventListener(MouseEvent.CLICK, mostrarMapa);
			} else bMapa.visible=false;
			var ahora:Date=new Date();
			tActualizacion.text="Ultima actualización: "+Global.padding(ahora.hours.toString())+":"+Global.padding(ahora.minutes.toString());
		
			// cargar logo del local
			if (refPromo.local_logo!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoPromoDetalleCargada);
				foto.load(new URLRequest(Global.serverImages+refPromo.local_logo));
			}
			
			Global.main.contentArea.resize(); // actualizar/area
		}
		
		private function mostrarMapa(e:MouseEvent) {
			navigateToURL(new URLRequest(Global.toGoogleMaps(refPromo.local_gps_lon,refPromo.local_gps_lat)));
		}
		
		private function fotoPromoDetalleCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
			foto.addEventListener(MouseEvent.CLICK, Global.ampliarFoto);
		}
		
		
	}
	
}
