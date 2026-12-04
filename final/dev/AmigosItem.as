package  {
	
	import flash.display.MovieClip;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	
	public class AmigosItem extends MovieClip {
		
		public var usuario_id:Number=NaN;
		public var ref:Object=null;
		
		private var foto:Loader=new Loader();
		
		public function AmigosItem(reference:Object=null) {
			this.addChild(foto);
			// constructor code
			ref=reference;
			if (ref.usuario_id!=undefined) usuario_id=ref.usuario_id;
			if (ref.usuario_nombre!=undefined) tNombre.text=ref.usuario_nombre;
			if (ref.usuario_estado!=undefined) tEstado.text=ref.usuario_estado;
			if (ref.usuario_foto!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+ref.usuario_foto));
			}
			if (ref.evento_titulo!=undefined) tEventoTitulo.text="Estaré en "+ref.evento_titulo;
			if (ref.evento_fecha!=undefined) tEventoFecha.text="El "+Global.showFecha(Global.parseFecha(ref.evento_fecha));
			
			// enlace a detalle
			this.addEventListener(MouseEvent.CLICK, verDetalle);
		}
		
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
		}
		
		private function verDetalle(e:MouseEvent) {
			Global.main.gotoEstado(Estado.AMIGOS_DETALLE, ref.usuario_id);
		}
		
	}
	
}
