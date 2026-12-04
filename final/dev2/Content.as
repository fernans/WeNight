package  {
	
	import flash.display.MovieClip;
	import fl.events.ScrollEvent;
	import flash.geom.Rectangle;
	
	public class Content extends MovieClip {
		
		
		public function Content() {
			// constructor code
			scroll.addEventListener(ScrollEvent.SCROLL, scrollMove);
		}

		private var lastArea:Rectangle=null;
		
		private function scrollMove(e:ScrollEvent) {
			// mantenerme a la izquierda
			scroll.horizontalScrollPosition=0;
		}

		public function resize(area:Rectangle=null) {
			if (area==null) area=lastArea;
			lastArea=area;
			if (area==null) return;
			
			this.y=area.top;
			this.x=area.left;
			scroll.width=area.width;
			scroll.height=area.height;
			scroll.content.x=(scroll.width-scroll.content.width)*0.5;
			scroll.horizontalScrollPosition=scroll.verticalScrollPosition=0;
			scroll.update();
			trace("::: RESIZE ::: "+(scroll.content.width));
		}
		
		public function setContent(c:MovieClip=null) {
			var s:MovieClip=scroll.content as MovieClip;
			s.removeChildren();
			trace("Content setContent: "+c);			
			s.addChild(c);
			resize();
		}
		
	}
	
}
