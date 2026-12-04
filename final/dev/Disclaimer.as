package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	
	
	public class Disclaimer extends MovieClip {
		
		[Embed(source = "disclaimer.txt", mimeType = "application/octet-stream")]
		private var DisclaimerText:Class;
		
		public function Disclaimer() {
			// constructor code
			//texto.text="Cargando...";
			trace("Disclaimer cargando...");
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		private function init(e:Event=null) {
			var d:String=new DisclaimerText();
			texto.htmlText=d;
			//texto.htmlText="C<b><font color='red'>a</b></font>gar vez aa";
			//var sp:ScrollPain=(parent.parent) as ScrollPain;
			//sp.update();
			trace("____________________");
		}
	}
	
}
