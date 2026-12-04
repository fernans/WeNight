package  {
	
	import flash.display.MovieClip;
	import flash.geom.Rectangle;
	import flash.events.MouseEvent;
	import com.greensock.TweenNano;
	
	public class TopBar extends MovieClip {
		
		private var lastArea:Rectangle=null;
		
		public function TopBar() {
			// constructor code
			//logo.addEventListener(MouseEvent.CLICK, cerrarSesion);
			bAtras.addEventListener(MouseEvent.CLICK, atrasClick);
			bOpciones.addEventListener(MouseEvent.CLICK, opcionesClick);
			bBuscar.addEventListener(MouseEvent.CLICK, buscarClick);
			bRefrescar.addEventListener(MouseEvent.CLICK, refrescarClick);
			bOrdenar.addEventListener(MouseEvent.CLICK, ordenarCallbackFunc);
			bSolicitudes.addEventListener(MouseEvent.CLICK, solicitudesClick);
			bAtras.visible=false;
			mostrarCompleta(false);
		}
		
		public function resize(area:Rectangle=null) {
			
			if (area==null) area=lastArea;
			lastArea=area;
			
			// barra arriba
			this.y=area.top;
			// zona fondo
			fondo.x=area.left;
			fondo.y=0;
			fondo.width=area.width;
			
			// atras
			bAtras.x=area.left+(bAtras.height*0.0);	// totalmente arrimado al borde
			bAtras.y=(fondo.height*0.5);
			// logo
			logo.x=area.left;
			if (bAtras.visible) logo.x=bAtras.x+(bAtras.height*0.25); // un poco mas junto
			logo.y=(fondo.height*0.5);
			
			// opciones
			bOpciones.x=area.right-(bOpciones.height*0.2);	// mas  al borde
			bOpciones.y=(fondo.height*0.5);
			// buscar
			bBuscar.x=bOpciones.x-bOpciones.height-(bBuscar.height*0.1); // casi juntos
			bBuscar.y=(fondo.height*0.5);
			// refrescar
			bRefrescar.x=bBuscar.x-bBuscar.height-(bRefrescar.height*0.1); // casi juntos
			bRefrescar.y=(fondo.height*0.5);
			// ordenar
			bOrdenar.x=bRefrescar.x-bRefrescar.height-(bOrdenar.height*0.1); // casi juntos
			bOrdenar.y=(fondo.height*0.5);
			// solicitudes
			if (bOrdenar.visible) bSolicitudes.x=bOrdenar.x-bOrdenar.height-(bSolicitudes.height*0.1); // casi juntos
			else bSolicitudes.x=bRefrescar.x-bRefrescar.height-(bSolicitudes.height*0.1); // casi juntos
			bSolicitudes.y=(fondo.height*0.5);
		}
		
		public function cerrarSesion(e:MouseEvent=null) {
			// no "cerrar sesion" si aun no se ha iniciado (aun en inicio)
			if (Global.main.estado==Estado.INICIO) return;
			
			trace("... cerrando sesion...");
			Global.autoRefreshStop();
			Global.usuario=Usuario.clear();
			if (Global.amigos!=null) Global.amigos.show(Estado.NULO);
			if (Global.lugares!=null) Global.lugares.show(Estado.NULO);
			if (Global.promos!=null) Global.promos.show(Estado.NULO);
			if (Global.cuenta!=null) Global.cuenta.show(Estado.NULO);
			mostrarCompleta(false);
			this.ocultarAtras();
			Global.main.gotoEstado(Estado.INICIO);
		}
		
		public function mostrarCompleta(completa:Boolean=true) {
			bBuscar.visible=bOpciones.visible=bRefrescar.visible=completa;
			bSolicitudes.visible=bOrdenar.visible=false;
		}
		
		public function atrasClick(e:MouseEvent=null) {
			if (!bAtras.visible) return;	// solo si está disponible (visible)
			
			var lastY=Global.main.lastEstadoScroll;
			Global.main.gotoEstado(Global.main.lastEstado);
			bAtras.visible=false;	// esconder tras un salto atrás
			resize();
			TweenNano.delayedCall(0.5,Global.main.setScroll,[lastY]);
			//Global.main.setScroll(lastY);
		}
		public function mostrarAtras() {
			if (bAtras.visible==false) {
				bAtras.visible=true;
				this.resize();
			}
		}
		public function ocultarAtras() {
			if (bAtras.visible==true) {
				bAtras.visible=false;
				this.resize();
			}
		}
		
		private var ordenarCallback:Function=null;
		public function mostrarOrdenar(callback:Function=null) {
			if (bOrdenar.visible==false) {
				bOrdenar.visible=true;
				ordenarCallback=callback;
				this.resize();
			}
		}
		public function ocultarOrdenar() {
			if (bOrdenar.visible==true) {
				bOrdenar.visible=false;
				ordenarCallback=null;
				this.resize();
			}
		}
		public function ordenarCallbackFunc(e:MouseEvent=null) {
			if (ordenarCallback!=null) ordenarCallback.call(null,e);
		}
		
		public function opcionesClick(e:MouseEvent=null) {
			Global.main.gotoEstado(Estado.CUENTA_PREFERENCIAS);
			Global.main.buttonBar.activarBoton(Estado.CUENTA_PREFERENCIAS);
		}
		
		public function solicitudesClick(e:MouseEvent=null) {
			Global.main.gotoEstado(Estado.CUENTA_SOLICITUDES);
			Global.main.buttonBar.activarBoton(Estado.CUENTA_SOLICITUDES);
		}
		
		public function buscarClick(e:MouseEvent=null) {
			var ebuscar:Estado;
			trace("topbar buscar click: "+Global.main.estado.name);
			switch (Global.main.estado) {	
				case Estado.AMIGOS:
				case Estado.AMIGOS_DETALLE:
				case Estado.BUSCAR_SUBAMIGOS:	// de sub-amigos paso a buscar amigos (nuestros)
					ebuscar=Estado.BUSCAR_AMIGOS;
					break;
				case Estado.LUGARES:
				case Estado.LUGARES_DETALLE:
				case Estado.EVENTOS:
					ebuscar=Estado.BUSCAR_LUGARES;
					break;
				case Estado.PROMOS:
				case Estado.PROMOS_DETALLE:
					ebuscar=Estado.BUSCAR_PROMOS;
					break;
				// desde OTROS GENERICOS = ir a buscar amigos
				case Estado.CUENTA:
				case Estado.CUENTA_PREFERENCIAS:
				case Estado.CUENTA_SOLICITUDES:
					ebuscar=Estado.BUSCAR_AMIGOS;
					break;
				default:
				case Estado.INICIO:	// (desde inicio no deberia versi siquiera la topbar... pero, por si acaso)
					return; // no cambiar a ninguna ventana de busqueda
					break;
			}
			Global.main.gotoEstado(ebuscar);
			Global.main.buttonBar.activarBoton(ebuscar);
		}
		
		public function refrescarClick(e:MouseEvent=null) {
			Global.main.refresh();
		}

		// ------------------------------------------------------------ Comprobar Solicitudes pendientes
		public function refreshSolicitudes() {
			if (Global.requestOcupado()) TweenNano.delayedCall(1,refreshSolicitudes); // si ocupado, comprobar mas tarde (no es tan importante)
			else {
				Global.request("solicitudes_lista.php",{usuario_id:Global.usuario.id}, refreshSolicitudesLista);
			}
		}
		private function refreshSolicitudesLista(response:Object=null) {
			bSolicitudes.visible=false; // hasta que nos digan lo contrario, no hay solicitudes pendientes
			if (response!=null && response.data!=undefined) {
				var lista:Array=response.data as Array;
				if (lista!=null) {
					bSolicitudes.visible=(lista.length>0); // tenemos solicitudes pendientes
				}
			}
		}
		
		
	}
	
}
