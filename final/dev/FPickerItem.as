package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	
	
	public class FPickerItem extends MovieClip {
		
		public var index:int = -1;
		
		public function FPickerItem() {
			// constructor code
			stop();
			addEventListener(MouseEvent.CLICK, pulsado);
		}
		
		private function pulsado(e:MouseEvent=null) {
			// parent=dummy(content), parent=sprite(scroolpainRoot), parent=scrollpain, parent=FPicker
			var p:FPicker=parent.parent.parent.parent as FPicker;
			if (p!=null) {
				p.setSelected(this.index);
			}
		}
		
	}
	
}
