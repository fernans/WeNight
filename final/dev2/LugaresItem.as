package  {
	
	import flash.display.MovieClip;
	import flash.display.Loader;
	import flash.net.navigateToURL;
	import flash.net.URLRequest;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.ui.Mouse;
	
	
	public class LugaresItem extends MovieClip {
		
		public var local_id:Number=NaN;
		public var ref:Object=null;
		
		private var foto:Loader=new Loader();
		

		public function LugaresItem(reference:Object=null) {
			this.addChild(foto);
			
			// constructor code
			ref=reference;
			if (ref.local_id!=undefined) local_id=ref.local_id;
			if (ref.local_nombre!=undefined) tNombre.text=ref.local_nombre;
			if (ref.local_logo!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+ref.local_logo));
			}
			/// if (ref.local_distancia!=undefined) tDistancia.text="Distancia "+Global.kmShow(ref.local_distancia);
			
			if (ref.evento_titulo!=undefined) tEventoTitulo.text=ref.evento_titulo;
			if (ref.evento_fecha!=undefined) tEventoFecha.text=Global.showFecha(Global.parseFecha(ref.evento_fecha));
			/// if (ref.totalAsistentes!=undefined) tAsistentes.text="van a ir "+ref.totalAsistentes;
			if (ref.numAmigosAsistentes!=undefined) tAmigos.text="( "+ref.numAmigosAsistentes+" amigos)";
			
			if (ref.evento_id!=undefined) {
				if (ref.soyAsistente!=undefined && ref.soyAsistente>0) tAsistir.value=true;
				tAsistir.addEventListener(MouseEvent.CLICK, asistirClick);
			} else tAsistir.visible=false;
			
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
		
		private function asistirClick(e:MouseEvent) {
			Global.request("eventos_asistencia.php",{usuario_id:Global.usuario.id,evento_id:ref.evento_id,asistir:tAsistir.value});
		}
		
		private function mostrarMapa(e:MouseEvent) {
			navigateToURL(new URLRequest(Global.toGoogleMaps(ref.local_gps_lon,ref.local_gps_lat)));
		}
		
		private function verDetalle(e:MouseEvent) {
			if (e.target==bMapa || e.target==tAsistir) return; // no saltar a detalle si pulso en un boton activo
			Global.main.gotoEstado(Estado.LUGARES_DETALLE, ref.local_id);
		}
		
	}
	
}
