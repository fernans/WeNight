package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode
	import flash.geom.Rectangle;
	import flash.ui.Keyboard;
	import flash.events.KeyboardEvent;
	import flash.desktop.NativeApplication;
	
	public class WeNight extends MovieClip {
		
		public var topBar:TopBar=null;
		public var contentArea:Content=null;
		public var buttonBar:ButtonBar=null;
		public var banner:Banner=null;
		
		public function WeNight() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		private function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			
			stage.align=StageAlign.TOP_LEFT;
			stage.scaleMode=StageScaleMode.NO_SCALE;
			stage.addEventListener(Event.RESIZE, resize);
			
			Global.main=this;
			
			// catch Android BACK button
			NativeApplication.nativeApplication.addEventListener(KeyboardEvent.KEY_DOWN, keyDown, false, 0, true)

			this.gotoEstado(Estado.INICIO);
		}
	
		
		private function resize(e:Event) {			
			var guiSize:Rectangle = new Rectangle(0, 0, 800, 1200);
			var deviceSize:Rectangle = new Rectangle(0, 0, stage.stageWidth,stage.stageHeight);
			
			var appScale:Number = 1;
			var appSize:Rectangle = guiSize.clone();
			var appLeftOffset:Number = 0;
			var appTopOffset:Number = 0;
			
			// if device is wider than GUI's aspect ratio, height determines scale
			if ((deviceSize.width/deviceSize.height) > (guiSize.width/guiSize.height)) {
				appScale = deviceSize.height / guiSize.height;
			}
			// if device is taller than GUI's aspect ratio, width determines scale
			else {
				appScale = deviceSize.width / guiSize.width;
			}
			appSize.width = deviceSize.width / appScale;
			appSize.height = deviceSize.height / appScale;
			appLeftOffset = Math.round((appSize.width - guiSize.width) / 2);
			appTopOffset = Math.round((appSize.height - guiSize.height) / 2);
			// scale the entire interface
			this.scaleX=this.scaleY=appScale;
			// centere horizontally/vertically
			this.x = (appLeftOffset*appScale);
			this.y = (appTopOffset*appScale);
			
			// store/public device bounds
			Global.device.left=-appLeftOffset;
			Global.device.right=guiSize.right+appLeftOffset;
			Global.device.top=-appTopOffset;
			Global.device.bottom=guiSize.bottom+appTopOffset;	
			
			// propagar resize (a elementos fijos)
			var contentAreaRect:Rectangle=Global.device.clone();
			
			// fondo
			fondo.x=Global.device.left;
			fondo.y=Global.device.top;
			fondo.width=Global.device.width;
			fondo.height=Global.device.height;
			
			// topbar
			if (topBar!=null && topBar.visible) {
				topBar.resize(Global.device);
				contentAreaRect.top+=topBar.height;
			}
			// buttonBar
			if (buttonBar!=null && buttonBar.visible) {
				buttonBar.resize(Global.device);
				contentAreaRect.bottom-=buttonBar.height;
			}
			// banner
			if (banner!=null && banner.visible) {
				banner.resize(new Rectangle(Global.device.x,buttonBar.y-buttonBar.height,Global.device.width,Global.device.height));
				contentAreaRect.bottom-=banner.height;
			}
			// contentArea
			if (contentArea!=null && contentArea.visible) {
				contentArea.resize(contentAreaRect);
			}
		}
		
		// -------------------------------------------------------------------------------------------------
		
		public var estado:Estado=null;
		public var lastEstado:Estado=null;
		public var lastEstadoScroll:Number=NaN;
		
		public function setEstado(nuevo:Estado) {
			if (nuevo!=estado) {
				lastEstado=estado;
				if (contentArea!=null) lastEstadoScroll=contentArea.scroll.verticalScrollPosition;
				estado=nuevo;
				// mostrar boton atras
				if (topBar!=null && nuevo!=Estado.INICIO && lastEstado!=Estado.INICIO)
					topBar.mostrarAtras();
			}
		}
		public function setScroll(posY:Number=NaN) {
			if (!isNaN(posY) && contentArea!=null) contentArea.scroll.verticalScrollPosition=posY;
		}
		public function gotoEstado(nuevo:Estado, auxdata:Number=NaN) {
			// ocultar ordenar en barra superior si no es necesario
			if (topBar!=null) topBar.ocultarOrdenar();
			
			trace("WeNight gotoEstado: "+nuevo.name);
			if (nuevo==null) return;
			// salir del estado antiguo
			switch (estado) {
				case Estado.INICIO:
					InicioSalir();
					break;
				case Estado.AMIGOS:
				case Estado.AMIGOS_DETALLE:
					AmigosSalir();
					break;
				case Estado.LUGARES:
				case Estado.LUGARES_DETALLE:
					LugaresSalir();
					break;
				case Estado.EVENTOS:
					EventosSalir();
					break;
				case Estado.PROMOS:
				case Estado.PROMOS_DETALLE:
					PromosSalir();
					break;
				case Estado.CUENTA:
				case Estado.CUENTA_SOLICITUDES:
				case Estado.CUENTA_PREFERENCIAS:
					CuentaSalir();
					break;
				case Estado.BUSCAR:
					BuscarSalir();
					break;
				default:break;
			}
			// cambiar de estado
			setEstado(nuevo);
			// entrar al estado nuevo
			switch (estado) {
				case Estado.INICIO:
					InicioEntrar();
					break;
				case Estado.AMIGOS:
				case Estado.AMIGOS_DETALLE:
					AmigosEntrar(auxdata);
					break;
				case Estado.LUGARES:
				case Estado.LUGARES_DETALLE:
					LugaresEntrar(auxdata);
					break;
				case Estado.EVENTOS:
					EventosEntrar(auxdata);
					break;
				case Estado.PROMOS:
				case Estado.PROMOS_DETALLE:
					PromosEntrar(auxdata);
					break;
				case Estado.CUENTA:
				case Estado.CUENTA_SOLICITUDES:
				case Estado.CUENTA_PREFERENCIAS:
					CuentaEntrar();
					break;
				case Estado.BUSCAR:
				case Estado.BUSCAR_AMIGOS:
				case Estado.BUSCAR_SUBAMIGOS:
				case Estado.BUSCAR_GENTE:
				case Estado.BUSCAR_LUGARES:
				case Estado.BUSCAR_PROMOS:
					BuscarEntrar(auxdata);
					break;
				default:break;
			}
		}
		
		// --------------------------------------------------------------------------------------- INICIO
		
		private function InicioEntrar() {
			trace("WeNight : Inicio Entrar");
			
			// detener posible autorefresh ya iniciado (tras cerrar sesion)
			Global.autoRefreshStop();
			
			// crear interfaz inicial
			if (topBar==null) topBar=new TopBar();
			this.addChild(topBar);
			
			if (contentArea==null) contentArea=new Content();
			this.addChild(contentArea);
			
			if (buttonBar==null) buttonBar=new ButtonBar();
			this.addChild(buttonBar);
			buttonBar.visible=false;
			
			if (banner==null) banner=new Banner();
			this.addChild(banner);
			banner.visible=false;
			
			// mostrar pantalla de inicio de sesion
			contentArea.setContent(new Inicio());
			resize(null);
		}
		private function InicioSalir() {
			trace("WeNight : Inicio Salir");
			// activar GPS para busquedas por distancia
			Global.gpsInit();
			topBar.mostrarCompleta(true);
			if (buttonBar!=null) buttonBar.visible=true;
			Global.autoRefreshInit();
		}
		public function InicioFin() {
			trace("WeNight : Inicio Fin");
			// saltar a "Landing Page" Amigos
			this.gotoEstado(Estado.AMIGOS);
		}

		// --------------------------------------------------------------------------------------- AMIGOS

		private function AmigosEntrar(am_id:Number=NaN) {
			trace("WeNight : Amigos Entrar");
			// mostrar pantalla de amigos
			if (Global.amigos==null) Global.amigos=new Amigos();
			banner.visible=false; // pantalla amigos SIN publicidad
			if (buttonBar!=null) buttonBar.visible=true; // asegurar barra de botones inferior
			contentArea.setContent(Global.amigos);
			buttonBar.activarBoton(this.estado);
			resize(null);
			Global.amigos.show(this.estado, am_id);
		}
		private function AmigosSalir() {
			trace("WeNight : Amigos Salir");
		}
		
		// --------------------------------------------------------------------------------------- LUGARES

		private function LugaresEntrar(lg_id:Number=NaN) {
			trace("WeNight : Lugares Entrar");
			// mostrar pantalla de lugares
			if (Global.lugares==null) Global.lugares=new Lugares();
			banner.visible=true; // pantalla lugares CON publicidad
			if (buttonBar!=null) buttonBar.visible=true; // asegurar barra de botones inferior
			contentArea.setContent(Global.lugares);
			buttonBar.activarBoton(this.estado);
			resize(null);
			Global.lugares.show(this.estado, lg_id);
			banner.show();	// cargar publicidad (despues de cargar la pantalla con sus datos, mas importante)
		}
		private function LugaresSalir() {
			trace("WeNight : Lugares Salir");
		}
		
		// --------------------------------------------------------------------------------------- EVENTOS

		private function EventosEntrar(ev_id:Number=NaN) {
			trace("WeNight : Eventos Entrar");
			// mostrar pantalla de eventos
			if (Global.eventos==null) Global.eventos=new Eventos();
			banner.visible=false; // pantalla lugares SIN publicidad
			if (buttonBar!=null) buttonBar.visible=true; // asegurar barra de botones inferior
			contentArea.setContent(Global.eventos);
			buttonBar.activarBoton(this.estado);
			resize(null);
			Global.eventos.show(this.estado, ev_id);
		}
		private function EventosSalir() {
			trace("WeNight : Eventos Salir");
		}
		
		// --------------------------------------------------------------------------------------- PROMOS

		private function PromosEntrar(pr_id:Number=NaN) {
			trace("WeNight : Promos Entrar");
			// mostrar pantalla de promos
			if (Global.promos==null) Global.promos=new Promos();
			banner.visible=true; // pantalla promos CON publicidad
			if (buttonBar!=null) buttonBar.visible=true; // asegurar barra de botones inferior
			contentArea.setContent(Global.promos);
			buttonBar.activarBoton(this.estado);
			resize(null);
			Global.promos.show(this.estado, pr_id); // Estado.PROMOS
			banner.show();	// cargar publicidad (despues de cargar la pantalla con sus datos, mas importante)
		}
		private function PromosSalir() {
			trace("WeNight : Promos Salir");
		}
		
		// --------------------------------------------------------------------------------------- CUENTA

		private function CuentaEntrar() {
			trace("WeNight : Cuenta Entrar");
			// mostrar pantalla de Mi Cuenta
			if (Global.cuenta==null) Global.cuenta=new Cuenta();
			banner.visible=false; // pantalla cuenta SIN publicidad
			if (buttonBar!=null) buttonBar.visible=true; // asegurar barra de botones inferior
			contentArea.setContent(Global.cuenta);
			buttonBar.activarBoton(this.estado);
			resize(null);
			Global.cuenta.show(this.estado);	// Estado.CUENTA
		}
		private function CuentaSalir() {
			trace("WeNight : Cuenta Salir");
		}
		
		// --------------------------------------------------------------------------------------- BUSCAR

		private function BuscarEntrar(am_id:Number=NaN) {
			trace("WeNight : Buscar Entrar");
			// mostrar pantalla de Buscar
			if (Global.buscar==null) Global.buscar=new Buscar();
			banner.visible=false; // pantalla buscar SIN publicidad
			if (buttonBar!=null) buttonBar.visible=true; // asegurar barra de botones inferior
			contentArea.setContent(Global.buscar);
			buttonBar.activarBoton(this.estado);
			resize(null);
			Global.buscar.show(this.estado, am_id);	// Estado.BUSCAR y subs
		}
		private function BuscarSalir() {
			trace("WeNight : Buscar Salir");
		}

		// -------------------------------------------------------------------------------------------------
		
		public function refresh() {
			// recarga el contenido actual
			// con lo mismo con lo que se esté
			trace("REFRESH");
			switch(this.estado) {
				case Estado.AMIGOS:
				case Estado.AMIGOS_DETALLE:
					if (Global.amigos!=null) Global.amigos.refresh();
					break;
				case Estado.LUGARES:
				case Estado.LUGARES_DETALLE:
					if (Global.lugares!=null) Global.lugares.refresh();
					break;
				case Estado.EVENTOS:
					if (Global.eventos!=null) Global.eventos.refresh();
					break;
				case Estado.PROMOS:
				case Estado.PROMOS_DETALLE:
					if (Global.promos!=null) Global.promos.refresh();
					break;
				case Estado.CUENTA:
				case Estado.CUENTA_SOLICITUDES:
				case Estado.CUENTA_PREFERENCIAS:
					if (Global.cuenta!=null) Global.cuenta.refresh();
					break;
				case Estado.BUSCAR:
				case Estado.BUSCAR_AMIGOS:
				case Estado.BUSCAR_GENTE:
				case Estado.BUSCAR_LUGARES:
				case Estado.BUSCAR_PROMOS:
					if (Global.buscar!=null) Global.buscar.refresh();
					break;
				default:
					break;
			}
			// comprobar nuevas solicitudes pendientes
			this.topBar.refreshSolicitudes();
		}
		
		
		// handle Android BACK button
		protected function keyDown(event:KeyboardEvent):void {
			if( event.keyCode == Keyboard.BACK )
			{
				event.preventDefault();
				event.stopImmediatePropagation();
				// si no tenemos un mensaje en modal (picker)(espera)(alerta)
				if (!Global.modal) {
					//handle the button press here. 
					if (this.topBar!=null) this.topBar.atrasClick();
				}
			}
		}
		
		// -------------------------------------------------------------------------------------------------
		
	}
	
}
