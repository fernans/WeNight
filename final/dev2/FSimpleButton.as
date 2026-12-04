package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	
	public class FSimpleButton extends MovieClip {
		
		public static const UP:Number=1;
		public static const OVER:Number=2;
		public static const DOWN:Number=3;
		public static const ON:Number=DOWN;
		public static const OFF:Number=UP;
		
		private var activo:Boolean=false;
		
		public function FSimpleButton() {
			// constructor code
			gotoAndStop(UP);
			
			addEventListener(MouseEvent.MOUSE_OVER, setOver);
			addEventListener(MouseEvent.MOUSE_OUT, setUp);
			addEventListener(MouseEvent.MOUSE_UP, setUp);
			addEventListener(MouseEvent.MOUSE_DOWN, setDown);
		}
		
		private function setOver(e:MouseEvent) {
			if (activo) {}
			else gotoAndStop(OVER);
		}
		private function setDown(e:MouseEvent) {
			gotoAndStop(DOWN);
		}
		private function setUp(e:MouseEvent) {
			if (activo) gotoAndStop(ON);
			else gotoAndStop(UP);
		}
		
		
		public function off():void {
			activo=false;
			gotoAndStop(OFF);
		}
		
		public function on():void {
			activo=true;
			gotoAndStop(ON);
		}
		
	}
	
}
