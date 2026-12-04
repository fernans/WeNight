package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import com.greensock.TweenNano;
	
	public class Mensajes extends MovieClip {
		
		private var userInteractive:Boolean=true;
		
		public function Mensajes() {
			// constructor code
			ocultar();
			bandeja.addEventListener(MouseEvent.CLICK, clicked);
			// this (ambos: fondo y bandeja)
		}
		
		private function clicked(e:MouseEvent=null) {
			if (this.userInteractive) ocultar();
		}
				
		public function ocultar() {
			visible=false;
			Global.modal=false;	// indicar que YA NO tenemos mensaje modal activo
		}
		
		private function mostrar() {
			Global.modal=true;	// indicar que tenemos mensaje modal activo
			// asegurarse de que esta on-top
			if (Global.main!=null) {
				Global.main.setChildIndex(this,Global.main.numChildren-1);
			}
			// centrar fondo
			fondo.x=Global.device.left;
			fondo.y=Global.device.top;
			fondo.width=Global.device.width;
			fondo.height=Global.device.height;
			// centrar bandeja
			bandeja.x=Global.device.left+(Global.device.width*0.5);
			bandeja.y=Global.device.top+(Global.device.height*0.5);
			// centrar texto
			bandeja.texto.y=-bandeja.texto.textHeight*0.5;
			visible=true;
		}
		
		// -----------------------------------
		
		public function alerta(m:String=null) {
			if (m==null) ocultar();
			else {
				this.userInteractive=true;
				this.bandeja.anim.visible=false;
				this.bandeja.texto.text=m;
				this.bandeja.visible=true;
				mostrar();
			}
		}
		
		// -----------------------------------
		
		public function espera() {
			this.userInteractive=false;
			this.bandeja.anim.visible=true;
			this.bandeja.texto.text="";
			this.bandeja.visible=false;	// retrasar su aparición
			TweenNano.delayedCall(2, bandejaShow);
			mostrar();
		}
		
		private function bandejaShow() {
			// si todavia estoy visible
			if (this.visible) {
				// mostrar bandeja (con anim espera)
				this.bandeja.visible=true;
			}
		}
		
		// -----------------------------------
		
	}
	
}
