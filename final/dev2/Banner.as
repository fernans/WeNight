package  {
	
	import flash.display.MovieClip;
	import flash.geom.Rectangle;
	import com.greensock.TweenNano;
	import flash.display.Loader;
	import flash.net.navigateToURL;
	import flash.net.URLRequest;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	public class Banner extends MovieClip {

		private var lastId:Number=-1;
		private var linkTo:String=null;
		private var foto:Loader=null;
		
		public function Banner() {
			// constructor code
			this.addEventListener(MouseEvent.CLICK, bannerClick);
		}
		
		public function resize(area:Rectangle) {
			this.scaleX=this.scaleY=1; // original size
			this.scaleX=this.scaleY=(area.width/this.width);
			this.x=area.left;
			this.y=area.y;
		}

		public function show() {
			if (Global.requestOcupado()) {
				// postponer cargar de banner a cuando terminen las consultas de usuario (mas importantes)
				TweenNano.delayedCall(1, show);
			} else pedirBanner(); // cargar banner inmediatamente
		}
		
		private function pedirBanner() {
			var params:Object={banner_id:lastId}; //{usuario_id:Global.usuario.id, orden:ordenOptions[orden]};
			// entregar coordenadas de gps
			if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
				params.gps_lat=Global.gps_lat;
				params.gps_lon=Global.gps_lon;
			} else {
				// entregar coordenadas de usuario (zona), si no tiene activo el gps
				params.gps_lat=Global.usuario.gps_lat;
				params.gps_lon=Global.usuario.gps_lon;
			}
			Global.request("banner.php", params, recibidoBanner);
		}
		
		private function recibidoBanner(response:Object) {
			if (response!=null) {
				if (response.banner_id!=undefined) lastId=response.banner_id;
				if (response.banner_image!=undefined) {
					// crear elemento loader
					if (foto==null) {
						foto=new Loader();
						this.addChild(foto);
						foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
					}
					// cargar imagen
					foto.load(new URLRequest(Global.serverImages+response.banner_image));
				}
				if (response.banner_url!=undefined) {
					linkTo=response.banner_url;
				} else linkTo=null;
			}
		}
		
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
		}
		
		private function bannerClick(e:MouseEvent=null) {
			if (linkTo!=null) navigateToURL(new URLRequest(linkTo));
		}
			

	}
	
}
