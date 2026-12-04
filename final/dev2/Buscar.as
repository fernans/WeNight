package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	
	public class Buscar extends MovieClip {
		
		public var estado:Estado=null;
		// informacion sobre el amigo sobre el cual buscar sub-amigos
		public var amigoId:Number=NaN;
		public var refAmigo:Object=null;
		
		public function Buscar() {
			stop();
			// constructor code
			bCampo.addEventListener(MouseEvent.CLICK, campoClick);
			bBuscar.addEventListener(MouseEvent.CLICK, buscarClick);
		}
		
		public function show(nuevoEstado:Estado=null, id:Number=NaN) {
			amigoId=NaN;	// si se indica "expresamente", tomar para BUSCAR_SUBAMIGOS
			if ((nuevoEstado!=null && nuevoEstado!=estado) || (!isNaN(id) && id!=amigoId)) {
				if (!isNaN(id)) amigoId=id;	// amigo sobre el que mostrar info
				// cambiar de estado
				gotoEstado(nuevoEstado);
			}
			// actualizar/area
			Global.main.contentArea.resize();
		}
		
		private function gotoEstado(e:Estado=null) {
			if (e==null) return;
			estado=e;
			switch(e) {
				default:
				case Estado.BUSCAR:
				case Estado.BUSCAR_AMIGOS:
				case Estado.BUSCAR_SUBAMIGOS:
					amigosEntrar();
					break;
				case Estado.BUSCAR_GENTE:
					genteEntrar();
					break;
				case Estado.BUSCAR_LUGARES:
					lugaresEntrar();
					break;
				case Estado.BUSCAR_PROMOS:
					promosEntrar();
					break;
			}
		}
		
		public function refresh() {
			if (estado==null) return;
			switch(estado) {
				default:
				case Estado.BUSCAR:
				case Estado.BUSCAR_AMIGOS:
				case Estado.BUSCAR_SUBAMIGOS:
					amigosBuscar();
					break;
				case Estado.BUSCAR_GENTE:
					genteBuscar();
					break;
				case Estado.BUSCAR_LUGARES:
					lugaresBuscar();
					break;
				case Estado.BUSCAR_PROMOS:
					promosBuscar();
					break;
			}
		}
		
		// ------------- picker
		private var campoValores:Array=["Amigos","Gente","Lugares","Promos"];
		private var campoId:Number=0;
		private function campoClick(e:Event) {
			if (!Global.picker(campoValores,campoId,campoPicked)) {
				// simular cambio de valor (al siguiente)
				campoId++;
				if (campoId>=campoValores.length) campoId=0;
				trace("picker simulado");
				campoPicked(campoId);
			}
		}
		private function campoPicked(selectedIndex:Number) {
			if (selectedIndex>-1 && selectedIndex<campoValores.length) {
				switch(selectedIndex) {
					default:
					case 0:
						gotoEstado(Estado.BUSCAR_AMIGOS);
						break;
					case 1:
						gotoEstado(Estado.BUSCAR_GENTE);
						break;
					case 2:
						gotoEstado(Estado.BUSCAR_LUGARES);
						break;
					case 3:
						gotoEstado(Estado.BUSCAR_PROMOS);
						break;
				}
			}
		}
		
		private function buscarClick(e:Event=null) {
			// vaciar lista
			lista.removeChildren();
			// buscar (que segun estado)
			switch(this.estado) {
				default:
				case Estado.BUSCAR:
				case Estado.BUSCAR_AMIGOS:
					amigosBuscar();
					break;
				case Estado.BUSCAR_GENTE:
					genteBuscar();
					break;
				case Estado.BUSCAR_LUGARES:
					lugaresBuscar();
					break;
				case Estado.BUSCAR_PROMOS:
					promosBuscar();
					break;
			}
		}
		
		// ----------------------------------------------------------- BUSCAR AMIGOS+SUBAMIGOS
		private function amigosEntrar() {
			if (estado==Estado.BUSCAR_AMIGOS) {
				gotoAndStop("lista");
				tFacebook.visible=bFacebook.visible=(Global.facebook!=null && Global.facebook.isSessionOpen);
				bFacebook.value=false;
				tFiltro.text="";
				tCampo.text=campoValores[campoId=0]; // "Amigos";
				lista.removeChildren();
			} else if (estado==Estado.BUSCAR_SUBAMIGOS) {
				gotoAndStop("subamigos");
				amigosSubEntrar();
			}
		}
		
		// ----------------------------------------------------------- BUSCAR SUBAMIGOS
		private function amigosSubEntrar() {
			tNombre.text="";
			lista.removeChildren();
			// cargar detalle del amigo (amigoId)
			Global.request("amigos_detalle.php",{usuario_id:Global.usuario.id, amigo_id:amigoId}, amigosDetalleResponse);
		}
		private function amigosDetalleResponse(response:Object) {
			//Global.traceObject(response);
			if (response.usuario_nombre!=undefined) tNombre.text=response.usuario_nombre;

			// cargar lista de amigos (amigosBuscarSub)
			var params:Object={usuario_id:Global.usuario.id, amigo_id:amigoId, orden:"alfa"};
			Global.request("amigos_lista_sub.php", params, amigosListaResponse);
		}
		
		// ----------------------------------------------------------- BUSCAR AMIGOS
		
		private function amigosBuscar() {
			trace("buscando amigos... ("+tFiltro.text+")");
			if (bFacebook.value) {
				trace("EN FACEBOOK");
				if (Global.facebook!=null && Global.facebook.isSessionOpen) {
					// pedir lista de id-amigos, nombres  en facebook
					Global.facebook.requestWithGraphPath("/me/friends", {access_token:Global.facebook.accessToken}, "GET", amigosFacebookResponse);
				}
			} else {
				amigosBuscarFacebook(null);	// buscar sin ids de facebook
			}
		}
		private function amigosFacebookResponse($data:Object) {
			trace("recibida lista de ids amigos facebook");
			//trace(JSON.stringify($data));
			//arrayAmigos=$data.data;
			for each(var amigo:Object in $data.data) {
				trace("  amigo: "+amigo.id+"  "+amigo.name);
			}
			amigosBuscarFacebook($data.data);
		}
		
		private function amigosBuscarFacebook(amface:Array=null) {
			var params:Object={usuario_id:Global.usuario.id, orden:"alfa"}; //, orden:ordenOptions[orden]};
			if (tFiltro.text!="") params.filtro=tFiltro.text;
			if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
				params.gps_lat=Global.gps_lat;
				params.gps_lon=Global.gps_lon;
			}
			if (amface!=null) {
				// agregar lista de amigos de facebook
				var sugerir:Array=new Array();
				for each(var amigo:Object in amface) {
					sugerir.push({id_redsocial:amigo.id, tipo_redsocial:Global.facebook_tiporedsocial});
				}
				params.amigos=JSON.stringify(sugerir);
			}
			Global.request("amigos_lista.php", params, amigosListaResponse);
		}
		
		
		private function amigosListaResponse(response:Object) {
			lista.removeChildren();
			for each(var amigo:Object in response.data) {
				trace("_____amigo");
				//Global.traceObject(amigo);
				if (amigo.esAmigo!=undefined && amigo.esAmigo>0) { 
					// amigos = mostrar todos los datos (estado, acceso a detalle, etc)
					var item:AmigosItem=new AmigosItem(amigo);
					item.y=lista.height;
					lista.addChild(item);
				} else {
					// amigos de facebook = aun-no-amigos, mostrar solicitud
					var sol:SolicitudItem=new SolicitudItem(amigo);
					sol.invitando(true);
					sol.y=lista.height;
					lista.addChild(sol);
				}
			}
			Global.main.contentArea.resize();
		}
		
		// ----------------------------------------------------------- BUSCAR GENTE
		private function genteEntrar() {
			gotoAndStop("lista");
			tFacebook.visible=bFacebook.visible=false;
			tFiltro.text="";
			tCampo.text=campoValores[campoId=1]; // "Gente";
			lista.removeChildren();
		}
		
		private function genteBuscar() {
			if (tFiltro.text.length<1) return;	// obligar algo en el filtro
			trace("buscando gente... ("+tFiltro.text+")");
			var params:Object={usuario_id:Global.usuario.id, orden:"alfa"}; //, orden:ordenOptions[orden]};
			if (tFiltro.text!="") params.filtro=tFiltro.text;
			if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
				params.gps_lat=Global.gps_lat;
				params.gps_lon=Global.gps_lon;
			}
			Global.request("gente_lista.php", params, genteListaResponse);
		}
		
		private function genteListaResponse(response:Object) {
			lista.removeChildren();
			for each(var gente:Object in response.data) {
				trace("_____gente");
				//Global.traceObject(gente);
				var item:SolicitudItem=new SolicitudItem(gente);
				item.invitando(true);	// estamos invitando (no viendo solicitudes a nosotros)
				item.y=lista.height;
				lista.addChild(item);
			}
			Global.main.contentArea.resize();
		}
		
		// ----------------------------------------------------------- BUSCAR LUGARES
		private function lugaresEntrar() {
			gotoAndStop("lista");
			tFacebook.visible=bFacebook.visible=false;
			tFiltro.text="";
			tCampo.text=campoValores[campoId=2]; // "Lugares";
			lista.removeChildren();
		}
		
		private function lugaresBuscar() {
			if (tFiltro.text.length<1) return;	// obligar algo en el filtro
			trace("buscando lugares... ("+tFiltro.text+")");
			var params:Object={usuario_id:Global.usuario.id, orden:"alfa"}; //, orden:ordenOptions[orden]};
			if (tFiltro.text!="") params.filtro=tFiltro.text;
			if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
				params.gps_lat=Global.gps_lat;
				params.gps_lon=Global.gps_lon;
			}
			Global.request("locales_lista.php", params, lugaresListaResponse);
		}
		
		private function lugaresListaResponse(response:Object) {
			lista.removeChildren();
			for each(var lugar:Object in response.data) {
				trace("_____lugar");
				//Global.traceObject(local);
				var item:LugaresItem=new LugaresItem(lugar);
				item.y=lista.height;
				lista.addChild(item);
			}
			Global.main.contentArea.resize();
		}
		
		// ----------------------------------------------------------- BUSCAR PROMOS
		private function promosEntrar() {
			gotoAndStop("lista");
			tFacebook.visible=bFacebook.visible=false;
			tFiltro.text="";
			tCampo.text=campoValores[campoId=3]; // "Promos";
			lista.removeChildren();
		}
		
		private function promosBuscar() {
			if (tFiltro.text.length<1) return;	// obligar algo en el filtro
			trace("buscando promos... ("+tFiltro.text+")");
			var params:Object={usuario_id:Global.usuario.id, orden:"alfa"}; //, orden:ordenOptions[orden]};
			if (tFiltro.text!="") params.filtro=tFiltro.text;
			if (!isNaN(Global.gps_lat) && !isNaN(Global.gps_lon)) {
				params.gps_lat=Global.gps_lat;
				params.gps_lon=Global.gps_lon;
			}
			Global.request("promos_lista.php", params, promosListaResponse);
		}
		
		private function promosListaResponse(response:Object) {
			lista.removeChildren();
			for each(var promo:Object in response.data) {
				trace("_____lugar");
				//Global.traceObject(promo);
				var item:PromosItem=new PromosItem(promo);
				item.y=lista.height;
				lista.addChild(item);
			}
			Global.main.contentArea.resize();
		}
		
		
		// -------------------------------------------------------------------------
		
	}
	
}
