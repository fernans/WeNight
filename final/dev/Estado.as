package  {
	
	public class Estado {

		private var _name:String=null;
		public function get name():String {return this._name;}
				
		public function Estado(_name:String=null) {
			this._name=_name;
		}
		
		// -----------------------------------------------------------------------------
		
		// estados
		public static const NULO:Estado=new Estado("nulo");
		public static const INICIO:Estado=new Estado("Inicio");	
		public static const AMIGOS:Estado=new Estado("Amigos");					
		public static const AMIGOS_DETALLE:Estado=new Estado("Amigos_Detalle");
		public static const LUGARES:Estado=new Estado("Lugares");
		public static const LUGARES_DETALLE:Estado=new Estado("Lugares_Detalle");
		public static const EVENTOS:Estado=new Estado("Eventos");
		public static const PROMOS:Estado=new Estado("Promos");				
		public static const PROMOS_DETALLE:Estado=new Estado("Promos_Detalle");
		public static const CUENTA:Estado=new Estado("Cuenta");				
		public static const CUENTA_SOLICITUDES:Estado=new Estado("Cuenta_Solicitudes");
		public static const CUENTA_PREFERENCIAS:Estado=new Estado("Cuenta_Preferencias");
		public static const BUSCAR:Estado=new Estado("Buscar");
		public static const BUSCAR_AMIGOS:Estado=new Estado("Buscar_Amigos");
		public static const BUSCAR_SUBAMIGOS:Estado=new Estado("Buscar_SubAmigos");
		public static const BUSCAR_GENTE:Estado=new Estado("Buscar_Gente");
		public static const BUSCAR_LUGARES:Estado=new Estado("Buscar_Lugares");
		public static const BUSCAR_PROMOS:Estado=new Estado("Buscar_Promos");
		
		

		// -----------------------------------------------------------------------------
	}
	
}
