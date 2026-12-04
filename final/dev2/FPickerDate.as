package  {
	
	import flash.display.MovieClip;
	import flash.display.Stage;
	import fl.events.ScrollEvent;
	import flash.events.MouseEvent;
	
	public class FPickerDate extends MovieClip {
		
		public var title:String=null;
		public var date:Date=null;
		public var closed:Function=null;
		
		public function FPickerDate() {
			// constructor code
			scrollD.addEventListener(ScrollEvent.SCROLL, scrollMove);
			scrollM.addEventListener(ScrollEvent.SCROLL, scrollMove);
			scrollY.addEventListener(ScrollEvent.SCROLL, scrollMove);
		}
		
		public function show(_stage:MovieClip=null) {
			if (date==null) date=new Date();	// HOY por defecto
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
				var ss:ScrollPain;
				var s:MovieClip;
				var atop:DummyArea;
				var abot:DummyArea;
				var item:FPickerItem;
				// DIAS
					ss=scrollD;
					s=ss.content as MovieClip;
					// agregar espacio arriba (para centrar)
					atop=new DummyArea();
					atop.width=ss.width;
					atop.height=ss.height*0.5;
					s.addChild(atop);
					// cada boton (dia)
					for (var op:Number=1;op<=31;op++) {
						item=new FPickerItem();
						item.texto.text=op.toString();
						item.index=op;
						item.y=s.height;
						item.addEventListener(MouseEvent.CLICK, itemClick);
						s.addChild(item);
					}
					// agregar espacio abajo (para centrar)
					abot=new DummyArea();
					abot.width=ss.width;
					abot.height=ss.height*0.5;
					abot.y=s.height;
					s.addChild(abot);
					// update scrollbars
					ss.update();
				// MESES
					ss=scrollM;
					s=ss.content as MovieClip;
					// agregar espacio arriba (para centrar)
					atop=new DummyArea();
					atop.width=ss.width;
					atop.height=ss.height*0.5;
					s.addChild(atop);
					// cada boton (dia)
					for each (var opm:String in Global.meses) {
						item=new FPickerItem();
						item.texto.text=opm;
						item.index=(s.numChildren-1);
						item.y=s.height;
						item.addEventListener(MouseEvent.CLICK, itemClick);
						s.addChild(item);
					}
					// agregar espacio abajo (para centrar)
					abot=new DummyArea();
					abot.width=ss.width;
					abot.height=ss.height*0.5;
					abot.y=s.height;
					s.addChild(abot);
					// update scrollbars
					ss.update();
				// YEARS
					ss=scrollY;
					s=ss.content as MovieClip;
					// agregar espacio arriba (para centrar)
					atop=new DummyArea();
					atop.width=ss.width;
					atop.height=ss.height*0.5;
					s.addChild(atop);
					// cada boton (dia)
					for (var opy:Number=((new Date()).fullYear-100);opy<((new Date()).fullYear+1);opy++) {
						item=new FPickerItem();
						item.texto.text=opy.toString();
						item.index=opy;
						item.y=s.height;
						item.addEventListener(MouseEvent.CLICK, itemClick);
						s.addChild(item);
					}
					// agregar espacio abajo (para centrar)
					abot=new DummyArea();
					abot.width=ss.width;
					abot.height=ss.height*0.5;
					abot.y=s.height;
					s.addChild(abot);
					// update scrollbars
					ss.update();
				// ------------------------------------
				setSelected();
				Global.modal=true;	// indicar que tenemos mensaje modal activo
			}
		}
		
		public function itemClick(e:MouseEvent=null) {
			// parent=dummy(content), parent=sprite(scroolpainRoot), parent=scrollpain, parent=FPicker
			var ss:ScrollPain=e.currentTarget.parent.parent.parent as ScrollPain;
			
			var prevDate:Number=date.month;	// detectar cambio de mes (por dia incorrecto > )
			if (ss==scrollD) {
				date.date=(e.currentTarget as FPickerItem).index;
			} else if (ss==scrollM) {
				prevDate=(e.currentTarget as FPickerItem).index;
				date.month=(e.currentTarget as FPickerItem).index;
			} else if (ss==scrollY) {
				date.fullYear=(e.currentTarget as FPickerItem).index;
			}
			if (date.month!=prevDate) date.date=0;	// corregir dia incorrecto (volver al ultimo del mes anterior)
			
			setSelected();	// marcar y centrar
		}

		private function setSelected() {
			// marcar seleccionado
			var s:MovieClip;
			var selitemD:FPickerItem=null;
			var selitemM:FPickerItem=null;
			var selitemY:FPickerItem=null;
			var j:int;
			var item:FPickerItem;
			// Dias
			s=scrollD.content as MovieClip;
			if (s!=null) {
				for (j=0; j<s.numChildren; j++) {
					item=s.getChildAt(j) as FPickerItem;
					if (item!=null) {
						if (item.index==date.date) {
							item.gotoAndStop("on");
							selitemD=item;
						} else item.gotoAndStop("off");
					}
				}
			}
			// Meses
			s=scrollM.content as MovieClip;
			if (s!=null) {
				for (j=0; j<s.numChildren; j++) {
					item=s.getChildAt(j) as FPickerItem;
					if (item!=null) {
						if (item.index==date.month) {
							item.gotoAndStop("on");
							selitemM=item;
						} else item.gotoAndStop("off");
					}
				}
			}
			// Years
			s=scrollY.content as MovieClip;
			if (s!=null) {
				for (j=0; j<s.numChildren; j++) {
					item=s.getChildAt(j) as FPickerItem;
					if (item!=null) {
						if (item.index==date.fullYear) {
							item.gotoAndStop("on");
							selitemY=item;
						} else item.gotoAndStop("off");
					}
				}
			}
			
			// centrar seleccionado
			// Dia
			if (selitemD!=null) scrollD.verticalScrollPosition=selitemD.y-(scrollD.height*0.5);
						   else scrollD.verticalScrollPosition=scrollD.height*0.5;
			// Mes
			if (selitemM!=null) scrollM.verticalScrollPosition=selitemM.y-(scrollM.height*0.5);
						   else scrollM.verticalScrollPosition=scrollM.height*0.5;
			// Year
			if (selitemY!=null) scrollY.verticalScrollPosition=selitemY.y-(scrollY.height*0.5);
						   else scrollY.verticalScrollPosition=scrollY.height*0.5;
			
			// centrar horizontal
			scrollD.horizontalScrollPosition=(scrollD.content.width*0.5)-(scrollD.width*0.5);
			scrollM.horizontalScrollPosition=(scrollM.content.width*0.5)-(scrollM.width*0.5);
			scrollY.horizontalScrollPosition=(scrollY.content.width*0.5)-(scrollY.width*0.5);

		}
		
		private function scrollMove(e:ScrollEvent) {
			// mantenerme a la izquierda
			var ss:ScrollPain=e.target as ScrollPain;
			ss.horizontalScrollPosition=(ss.content.width*0.5)-(ss.width*0.5);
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
				closed.call(null,date);
			}
		}
		
	}
	
}
