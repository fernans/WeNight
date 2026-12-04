package  {
	
	import flash.display.MovieClip;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import com.greensock.TweenNano;
	
	
	public class SolicitudItem extends MovieClip {
		
		public var usuario_id:Number=NaN;
		public var ref:Object=null;
		
		private var foto:Loader=new Loader();
		
		public function SolicitudItem(reference:Object=null) {
			this.addChild(foto);
			
			// constructor code
			ref=reference;
			if (ref.usuario_id!=undefined) usuario_id=ref.usuario_id;
			if (ref.usuario_nombre!=undefined) tNombre.text=ref.usuario_nombre;
			//if (ref.usuario_estado!=undefined) tEstado.text=ref.usuario_estado;
			if (ref.usuario_foto!=undefined) {
				foto.contentLoaderInfo.addEventListener(Event.COMPLETE, fotoCargada);
				foto.load(new URLRequest(Global.serverImages+ref.usuario_foto));
			}
			//if (ref.evento_titulo!=undefined) tEventoTitulo.text="Estaré en "+ref.evento_titulo;
			//if (ref.evento_fecha!=undefined) tEventoFecha.text="El "+ref.evento_fecha;
			
			// UBICACION
			if (ref.ubicacion!=undefined) tUbicacion.text=ref.ubicacion;
			if (ref.numAmigos!=undefined) tAmigos.text=ref.numAmigos+" amigos";
			if (ref.numAmigosComunes!=undefined) tAmigosComunes.text="( "+ref.numAmigosComunes+" comunes )";
			
			invitando(); // normalmente es ver solicitudes (aceptar/rechazar)
			
			bAceptar.addEventListener(MouseEvent.CLICK, bAceptarClick);
			bRechazar.addEventListener(MouseEvent.CLICK, bRechazarClick);
			bInvitar.addEventListener(MouseEvent.CLICK, bInvitarClick);
		}
		
		private function fotoCargada(e:Event) {
			foto.x=fotoSize.x;
			foto.y=fotoSize.y;
			foto.width=fotoSize.width;
			foto.height=fotoSize.height;
		}
		
		public function invitando(invitar:Boolean=false) {
			if (invitar) { // podemos INVITAR (si no es ya amigo)
				// en buscarGente se mostrarán boton invitar (o nada)
				bAceptar.visible=false;
				bRechazar.visible=false;
				if (ref.esAmigo) {
					// gente.esAmigo = true (no mostrar boton invitar)
					bInvitar.visible=false;
				} else {
					// gente.esAmigo = false (mostrar boton invitar)
					bInvitar.visible=true;
				}
			} else { // podemos ACEPTAR O RECHAZAR
				// en solicitudes se mostrarán botones aceptar/rechazar
				bInvitar.visible=false;
				bAceptar.visible=true;
				bRechazar.visible=true;
			}
		}

		// -------------------------------------------
		
		private function bInvitarClick(e:MouseEvent=null) {
			trace("enviar invitacion: "+Global.usuario.id+"=>"+usuario_id);
			if (!isNaN(usuario_id)) {
				Global.request("solicitudes_nueva.php", {usuario_id:Global.usuario.id, solicitante_id:usuario_id}, requestFinSolicitar);
			}
		}
		
		private function requestFinSolicitar(response:Object=null) {
			if (response!=null && response.pendiente!=undefined && response.pendiente>0) {
				Global.mensajes.alerta("Ya tienes una solicitud pendiente de este amigo");
			} else {
				Global.mensajes.alerta("Se ha enviado una Solicitud de Amistad.");
			}
		}
		
		// -------------------------------------------
		
		private function bAceptarClick(e:MouseEvent=null) {
			trace("aceptar solicitud de "+usuario_id);
			if (!isNaN(usuario_id)) {
				Global.request("solicitudes_respuesta.php", {usuario_id:Global.usuario.id, solicitante_id:usuario_id, aceptar:true}, requestFin);
			}
		}
		
		private function bRechazarClick(e:MouseEvent=null) {
			trace("rechazar solicitud de "+usuario_id);
			if (!isNaN(usuario_id)) {
				Global.request("solicitudes_respuesta.php", {usuario_id:Global.usuario.id, solicitante_id:usuario_id, aceptar:false}, requestFin);
			}
		}
		
		private function requestFin(response:Object=null) {
			Global.main.refresh();	// recargar lista (para eliminar solicitudes que ya no existen: aceptadas/rechazadas)
		}
		
		// -------------------------------------------
	}
	
}
