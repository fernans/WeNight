package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	
	public class Calendario extends MovieClip {
		
		private var mesActual:Date=null;
		
		public function Calendario() {
			// constructor code
			bPrev.addEventListener(MouseEvent.CLICK, prevClick);
			bNext.addEventListener(MouseEvent.CLICK, nextClick);
		}
		
		private var _cambioFecha:Function;
		public function setCallbackCambioFecha(cambioFecha:Function=null) {
			_cambioFecha=cambioFecha;
		}
		
		private function prevClick(e:MouseEvent) {
			if (_cambioFecha!=null && mesActual!=null) {
				mesActual.month--;
				_cambioFecha.call(null,mesActual);
			}
		}
		private function nextClick(e:MouseEvent) {
			if (_cambioFecha!=null && mesActual!=null) {
				mesActual.month++;
				_cambioFecha.call(null,mesActual);
			}
		}
		
		private var _clickEvento:Function=null;
		public function setCallbackClickEvento(clickEvento:Function=null) {
			_clickEvento=clickEvento;
		}
		
		private var itemClicked:CalendarioItem=null;
		private function eventoClicked(e:MouseEvent) {
			var item:CalendarioItem=e.currentTarget as CalendarioItem;
			if (item.id.length>1) {
				// multiples items el mismo dia
				itemClicked=item;
				Global.picker(item.titulo,-1,eventoMultipleClicked);
			} else if (item.id.length==1) {
				// unico item este dia
				eventoUnicoClicked(item.id[0]);
			}
		}
		private function eventoMultipleClicked(index:int=-1) {
			if (index>=0 && itemClicked!=null) {
				eventoUnicoClicked(itemClicked.id[index]);
				itemClicked=null;
			}
		}
		private function eventoUnicoClicked(id:Number) {
			if (_clickEvento!=null) _clickEvento.call(null,id);
		}
		
		public function show(mes:Date, eventos:Array=null) {
			dias.removeChildren();
			titulo.text=Global.meses[mes.month]+" "+mes.fullYear;
			
			// crear dias (31)
			mesActual=new Date(mes.fullYear,mes.month,1);
			var dia:Date=new Date(mes.fullYear,mes.month,1);
			var lastD:CalendarioItem=null;
			while (dia.month==mes.month) {
				var d:CalendarioItem=new CalendarioItem();
				d.tDia.text=dia.date.toFixed();
				dias.addChild(d);
				if (lastD==null) {
					// primer dia
					d.y=0;
					d.x=(d.width*(dia.day-1));
					if (dia.day==0) d.x=(d.width*6);	// correccion: domingo no es 7... sino 0
				} else {
					// siguientes dias
					d.y=lastD.y;
					d.x=lastD.x+lastD.width;
					if (d.x>(d.width*6)) {
						// salto de semana
						d.x=0;
						d.y+=d.height;
					}
				}
				//if (dia.day==0) d.setDomingo(); // marcar Domingos con otro color 
				// d set Evento
				marcarEvento(d,dia.date, eventos);
				if (d.id.length>0) {
					d.marca.visible=true;
					d.addEventListener(MouseEvent.CLICK, eventoClicked);
					// poner evento
				} else {
					d.marca.visible=false;
				}
				lastD=d;
				dia.date++;
			}
		}
		
		private function marcarEvento(item:CalendarioItem, d:Number, a:Array) {
			for each (var o:Object in a) {
				if (o.dia==d) {
					item.id.push(o.id);
					item.titulo.push(o.titulo);
				}
			}
		}
		
	}
	
}
