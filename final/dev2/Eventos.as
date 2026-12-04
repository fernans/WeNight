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
	
	public class Eventos extends MovieClip {
		
		public var estado:Estado=null;
		private var eventoId:Number=NaN;
		public var refEvento:Object=null;	
		private var foto:Loader=new Loader();
		
		public function Eventos() {
			// constructor code
			//show(Estado.EVENTOS);
		}
		
		public function show(nuevoEstado:Estado=null, id:Number=NaN) {
			if ((nuevoEstado!=null && nuevoEstado!=estado) || (!isNaN(id) && id!=eventoId)){
				if (!isNaN(id)) eventoId=id;	// evento sobre el que mostrar info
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
				case Estado.EVENTOS:
					eventosDetalle();
					break;
				default: break;
			}
		}

		public function refresh() {
			gotoEstado(estado);
		}
		
		//-------------------------------------------------------------- Detalle			
		private function eventosDetalle() {
			// cargar info del evento
			Global.request("eventos_detalle.php",{usuario_id:Global.usuario.id, evento_id:this.eventoId}, eventosDetalleResponse);
		}
		
		private function eventosDetalleResponse(response:Object) {
			refEvento=response;
			trace("_____evento_detalle");
			//Global.traceObject(response);	
			
			this.addChild(foto);
			galeria.removeChildren();
			
			tNombre.text="";
			if (response.local_nombre!=undefined) tNombre.text=response.local_nombre;
			tFecha.text="";
			if (response.evento_fecha!=undefined) tFecha.text=Global.showFecha(Global.parseFecha(response.evento_fecha));
			tDistancia.text="";
			if (Global.gps_on(false)) {
				if (response.local_distancia!=undefined) tDistancia.text="Distancia "+Global.kmShow(response.local_distancia);
			} else {
				tDistancia.text="Distancia: GPS off";
			}
			tDescripcion.text="";
			if (response.evento_titulo!=undefined) tDescripcion.text=response.evento_titulo;
			tAsistentes.text="";
			if (response.totalAsistentes!=undefined) tAsistentes.text=response.totalAsistentes+" van a ir";
			tAmigos.text="";
			if (response.numAmigosAsistentes!=undefined) tAmigos.text="("+response.numAmigosAsistentes+" amigos)";
			tInfo.text="";
			if (response.evento_info!=undefined) tInfo.text=response.evento_info;
			
			if (refEvento.local_gps_lon!=undefined && refEvento.local_gps_lat!=undefined) {
				bMapa.addEventListener(MouseEvent.CLICK, mostrarMapa);
			}
			if (refEvento.local_logo!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+refEvento.local_logo));
			}

			if (response.soyAsistente!=undefined && response.soyAsistente>0) tAsistir.value=true;
			tAsistir.addEventListener(MouseEvent.CLICK, asistirClick);
			tAmigos.addEventListener(MouseEvent.CLICK, selectFriend);
			
			listaOfertas=new Array();
			listaOfertasId=new Array();
			if (response.evento_promos!=undefined && response.evento_promos==true) { //response.evento_promos>0) {
				bOferta.visible=true;
				bOferta.addEventListener(MouseEvent.CLICK, ofertaClick);
				// precargo lista de promos
				Global.request("eventos_promos.php", {usuario_id:Global.usuario.id, evento_id:this.eventoId}, listaOfertasCargada);
			} else bOferta.visible=false;
			
			// cargar foto evento (grande)
			if (response.evento_foto!=undefined) {
				var l:Loader=new Loader();
				l.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoEventoCargada);
				l.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, fotoEventoFin);
				l.load(new URLRequest(Global.serverImages+response.evento_foto));
			}

		}
		
		private function selectFriend(e:MouseEvent) {
			if (refEvento!=null) {
				Global.selectFriend(refEvento.amigos);
			}
		}
		
		private function mostrarMapa(e:MouseEvent) {
			navigateToURL(new URLRequest(Global.toGoogleMaps(refEvento.local_gps_lon,refEvento.local_gps_lat)));
		}
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
		}
		
		private function asistirClick(e:MouseEvent) {
			Global.request("eventos_asistencia.php",{usuario_id:Global.usuario.id,evento_id:refEvento.evento_id,asistir:tAsistir.value});
		}
		
		private var listaOfertas:Array=new Array();
		private var listaOfertasId:Array=new Array();
		private function listaOfertasCargada(response:Object) {
			for each (var of:Object in response.data) {
				if (of.promo_id!=undefined && of.promo_titulo!=undefined) {
					listaOfertasId.push(of.promo_id);
					listaOfertas.push(of.promo_titulo);
					trace("  oferta: "+of.promo_id+" = "+of.promo_titulo);
				}
			}
		}
		private function ofertaClick(e:MouseEvent) {
			if (listaOfertas.length>0) {
				if (listaOfertas.length==1) {
					ofertaPicked(0);	// si solo una, seleccionada la primera-unica automaticamente
					return;
				}
				// mostrar pick list
				if (!Global.picker(listaOfertas,0,ofertaPicked)) {
					trace("simular pick 1a opcion");
					ofertaPicked(0);
				}
			}
		}
		private function ofertaPicked(selectedIndex:Number=-1)
        {
			if (!isNaN(selectedIndex) && selectedIndex>-1 && selectedIndex<listaOfertasId.length) {
				// saltar a ver la oferta
				trace("evento: "+refEvento.evento_id+" => ver oferta: "+listaOfertasId[selectedIndex]);
				Global.main.gotoEstado(Estado.PROMOS_DETALLE, listaOfertasId[selectedIndex]);
			}
		}
		
		private function fotoEventoCargada(e:Event) {
			var f:DisplayObject=(e.target as LoaderInfo).content;
			f.x=0;
			f.y=galeria.height;
			f.width=galeriaSize.width;
			f.scaleY=f.scaleX;
			galeria.addChild(f);
			fotoEventoFin();
		}
		
		private function fotoEventoFin(e:IOErrorEvent=null) {
			TweenNano.delayedCall(0.1,Global.main.contentArea.resize); // actualizar/area
		}
		
	}
	
}
