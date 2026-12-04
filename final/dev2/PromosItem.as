package  {
	
	import flash.display.MovieClip;
	import flash.display.Loader;
	import flash.net.navigateToURL;
	import flash.net.URLRequest;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.ui.Mouse;
	
	public class PromosItem extends MovieClip {
		
		public var promo_id:Number=NaN;
		public var ref:Object=null;
		
		private var foto:Loader=new Loader();
		
		
		public function PromosItem(reference:Object=null) {
			
			this.addChild(foto);
			
			// constructor code
			ref=reference;
			if (ref.promo_id!=undefined) promo_id=ref.promo_id;
			
			if (ref.local_nombre!=undefined) tNombre.text=ref.local_nombre;
			if (ref.local_logo!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+ref.local_logo));
			}
			///if (ref.local_distancia!=undefined) tDistancia.text="Distancia "+Global.kmShow(ref.local_distancia);
			
			if (ref.promo_titulo!=undefined) tPromoTitulo.text=ref.promo_titulo;
			if (ref.promo_fecha_ini!=undefined) tFechaIni.text=Global.showFecha(Global.parseFecha(ref.promo_fecha_ini));
			
			/*
			if (ref.evento_id!=undefined) {
				if (ref.soyAsistente!=undefined && ref.soyAsistente>0) tAsistir.value=true;
				tAsistir.addEventListener(MouseEvent.CLICK, asistirClick);
			} else tAsistir.visible=false;
			//*/
			
			if (ref.local_gps_lon!=undefined && ref.local_gps_lat!=undefined) {
				bMapa.addEventListener(MouseEvent.CLICK, mostrarMapa);
			}
			
			// enlace a detalle
			this.addEventListener(MouseEvent.CLICK, verDetalle);
		}
		
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
		}
		
		/*
		private function asistirClick(e:MouseEvent) {
			Global.request("eventos_asistencia.php",{usuario_id:Global.usuario.id,evento_id:ref.evento_id,asistir:tAsistir.value});
		}
		//*/
		
		private function mostrarMapa(e:MouseEvent) {
			navigateToURL(new URLRequest(Global.toGoogleMaps(ref.local_gps_lon,ref.local_gps_lat)));
		}
		
		private function verDetalle(e:MouseEvent) {
			if (e.target==bMapa) return; // || e.target==tAsistir) return; // no saltar a detalle si pulso en un boton activo
			Global.main.gotoEstado(Estado.PROMOS_DETALLE, ref.promo_id);
		}
		
	}
	
}
