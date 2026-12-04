package {
	import fl.containers.*;
	import flash.events.*;
	import flash.display.MovieClip;
	import flash.display.DisplayObjectContainer;
	import com.greensock.TweenNano;

	public class ScrollPain extends ScrollPane {
		private var tween:TweenNano=null;
		private var lastY:Number=NaN;
		private var lastTime:Date=null;
		
		private const minMoveDistance:Number=8;
		
		protected override function doStartDrag(arg0:MouseEvent):void {
			lastY=arg0.stageY;
			lastTime=new Date();
			if (tween) {
				tween.kill();
				tween=null;
			}
			
			super.doStartDrag(arg0);
		}

		protected override function endDrag(event:MouseEvent):void {
			// fix call to "endDrag" when already deleted from stage
			if (stage) {
				stage.removeEventListener(MouseEvent.MOUSE_MOVE, doDrag);
			}
			// re-allow click on children
			if ((this.content as DisplayObjectContainer)!=null) (this.content as DisplayObjectContainer).mouseChildren=true;
		
			// auto-scroll al soltar
			if (stage && lastTime!=null) {
				// si aun visible (en el stage)
				var diff:Number=((new Date().time)-lastTime.time);
				if (diff<400) {
					var dist:Number=(lastY-event.stageY);
					if (Math.abs(dist)>minMoveDistance) {
						var vel:Number=1000*dist/diff;
						tween=TweenNano.to(this,1,{verticalScrollPosition:this.verticalScrollPosition+vel}); //, onComplete:moveUp});
					}
				}

			}
		}
		protected override function doDrag(arg0:MouseEvent):void
		{
			if (Math.abs(arg0.stageY-lastY)>minMoveDistance) {
				// prevent click on drag
				if ((this.content as DisplayObjectContainer)!=null) (this.content as DisplayObjectContainer).mouseChildren=false;
			}
			
			super.doDrag(arg0);
		}
	}
}