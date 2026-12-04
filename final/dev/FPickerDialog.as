package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.display.Stage;
	
	
	public class FPickerDialog extends MovieClip {
		
		public var title:String=null;
		public var data:Array=null;
		public var closed:Function=null;
		
		public function FPickerDialog() {
			// constructor code
		}
		
		public function show(_stage:MovieClip=null) {
			if (_stage!=null) {
				_stage.addChild(this);
				// asegurarse de que esta on-top
				_stage.setChildIndex(this,_stage.numChildren-1);

				// centrar todo
				this.x=Global.device.left+(Global.device.width*0.5)-(this.width*0.5);
				this.y=Global.device.top+(Global.device.height*0.5)-(this.height*0.5);
				// centrar fondo
				fondo.x=Global.device.left-this.x;
				fondo.y=Global.device.top-this.y;
				fondo.width=Global.device.width;
				fondo.height=Global.device.height;
				
				// titulo
				if (title!=null) mensaje.text=title;
				
				// botones
				//bCancelar.addEventListener(MouseEvent.CLICK, cancel);
				//bAceptar.addEventListener(MouseEvent.CLICK, aceptar);
				
				// crear opciones (maximo 2) [si hacen falta mas... cambiar]
				if (data!=null) {
					if (data.length>0) {
						texto1.text=data[0];
						op1.addEventListener(MouseEvent.CLICK, pulsar);
					}
					if (data.length>0) {
						texto2.text=data[1];
						op2.addEventListener(MouseEvent.CLICK, pulsar);
					}
				}
				
				Global.modal=true;	// indicar que tenemos mensaje modal activo
			}
		}
		
		private function cancel(e:MouseEvent=null) {
			// remove this
			if (this.parent!=null) {
				this.parent.removeChild(this);
			}
			Global.modal=false;	// indicar que YA NO tenemos mensaje modal activo
		}

		private function pulsar(e:MouseEvent=null) {
			// eliminar dialogo
			cancel();
			// informar del cierre
			if (closed!=null) {
				if (e.target==op1) {
					closed.call(null,0);
				} else {
					closed.call(null,1);
				}
			}
		}
		
		
	}
	
}
