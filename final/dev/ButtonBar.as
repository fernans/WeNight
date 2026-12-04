package  {
	
	import flash.display.MovieClip;
	import flash.geom.Rectangle;
	import flash.events.MouseEvent;
	import flash.display.SimpleButton;
	
	public class ButtonBar extends MovieClip {
		
		
		public function ButtonBar() {
			// constructor code
			bAmigos.addEventListener(MouseEvent.CLICK, bAmigosClick);
			bLugares.addEventListener(MouseEvent.CLICK, bLugaresClick);
			bPromos.addEventListener(MouseEvent.CLICK, bPromosClick);
			bCuenta.addEventListener(MouseEvent.CLICK, bCuentaClick);
		}
		
		public function resize(area:Rectangle) {
			this.scaleX=this.scaleY=1; // original size
			this.scaleX=this.scaleY=(area.width/this.width);
			this.x=area.left;
			this.y=area.bottom;
		}
		
		//------------------------------------------------------------------------------------------
		
		public function activarBoton(e:Estado=null) {
			// desactivar todos inicialmente
			bAmigos.off();
			bLugares.off();
			bPromos.off();
			bCuenta.off();
			// activar segun estado
			switch (e) {
				case Estado.AMIGOS:
				case Estado.AMIGOS_DETALLE:
					bAmigos.on();
					break;
				case Estado.LUGARES:
				case Estado.LUGARES_DETALLE:
					bLugares.on();
					break;
				case Estado.PROMOS:
				case Estado.PROMOS_DETALLE:
					bPromos.on();
					break;
				case Estado.CUENTA:
				case Estado.CUENTA_SOLICITUDES:
				case Estado.CUENTA_PREFERENCIAS:
					bCuenta.on();
					break;
				default: break;
			}
		}
		
		//------------------------------------------------------------------------------------------
			
		private function bAmigosClick(e:MouseEvent=null) {
			Global.main.gotoEstado(Estado.AMIGOS);
			activarBoton(Estado.AMIGOS);
		}
		
		private function bLugaresClick(e:MouseEvent=null) {
			Global.main.gotoEstado(Estado.LUGARES);
			activarBoton(Estado.LUGARES);
		}
		
		private function bPromosClick(e:MouseEvent=null) {
			Global.main.gotoEstado(Estado.PROMOS);
			activarBoton(Estado.PROMOS);
		}
		
		private function bCuentaClick(e:MouseEvent=null) {
			Global.main.gotoEstado(Estado.CUENTA);
			activarBoton(Estado.CUENTA);
		}
		
		//------------------------------------------------------------------------------------------
	}
	
}
