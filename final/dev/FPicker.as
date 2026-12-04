package  {
	
	import flash.display.MovieClip;
	import flash.display.Stage;
	import fl.events.ScrollEvent;
	import flash.events.MouseEvent;
	
	public class FPicker extends MovieClip {
		
		public var title:String=null;
		public var data:Array=null;
		public var selected:int=-1;
		public var closed:Function=null;
		
		public function FPicker() {
			// constructor code
			scroll.addEventListener(ScrollEvent.SCROLL, scrollMove);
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
				if (title!=null) titulo.text=title;
				// botones
				bCancelar.addEventListener(MouseEvent.CLICK, cancel);
				bAceptar.addEventListener(MouseEvent.CLICK, aceptar);
				// crear opciones (en el ScrollPain)
				if (data!=null) {
					var s:MovieClip=scroll.content as MovieClip;
					// agregar espacio arriba (para centrar)
					var atop:DummyArea=new DummyArea();
					atop.width=scroll.width;
					atop.height=scroll.height*0.5;
					s.addChild(atop);
					// cada boton
					for each (var op:String in data) {
						var item:FPickerItem=new FPickerItem();
						item.texto.text=op;
						item.index=(s.numChildren-1);
						//if (item.index==selected) item.gotoAndStop("on");
						item.y=s.height;
						s.addChild(item);
					}
					// agregar espacio abajo (para centrar)
					var abot:DummyArea=new DummyArea();
					abot.width=scroll.width;
					abot.height=scroll.height*0.5;
					abot.y=s.height;
					s.addChild(abot);
					// update scrollbars
					scroll.update();
					setSelected(selected);
				}
				Global.modal=true;	// indicar que tenemos mensaje modal activo
			}
		}
		
		private function scrollMove(e:ScrollEvent) {
			// mantenerme a la izquierda
			scroll.horizontalScrollPosition=0;
		}
		
		public function setSelected(i:int=-1) {
			// marcar seleccionado
			selected=i;
			var s:MovieClip=scroll.content as MovieClip;
			var selitem:FPickerItem=null;
			if (s!=null) {
				for (var j:int=0; j<s.numChildren; j++) {
					var item:FPickerItem=s.getChildAt(j) as FPickerItem;
					if (item!=null) {
						if (item.index==selected) {
							item.gotoAndStop("on");
							selitem=item;
						} else item.gotoAndStop("off");
					}
				}
			}
			// centrar seleccionado
			if (selitem!=null) {
				(scroll as ScrollPain).verticalScrollPosition=selitem.y-(scroll.height*0.5);
			} else {
				(scroll as ScrollPain).verticalScrollPosition=scroll.height*0.5;
			}
		}
		
		private function cancel(e:MouseEvent=null) {
			// remove this
			if (this.parent!=null) {
				this.parent.removeChild(this);
			}
			Global.modal=false;	// indicar que YA NO tenemos mensaje modal activo
		}
		
		private function aceptar(e:MouseEvent=null) {
			// eliminar dialogo
			cancel();
			// informar del cierre
			if (closed!=null) {
				closed.call(null,selected);
			}
		}
		
	}
	
}
