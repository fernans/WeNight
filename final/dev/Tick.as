package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	
	
	public class Tick extends MovieClip {
		
		private var _value:Boolean=false;
		
		public function Tick() {
			// constructor code
			stop();
			addEventListener(MouseEvent.CLICK, clicked);
		}
		
		public function get value():Boolean {
			return _value;
		}
		public function set value(valor:Boolean) {
			_value=valor;
			gotoAndStop(_value?2:1);
		}
		
		public function clicked(e:MouseEvent=null) {
			value=!value;
		}
		
	}
	
}
