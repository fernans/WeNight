package  {
	
	public class Usuario {

		public var id:Number;
		public var redsocial_id:String;
		public var redsocial_tipo:Number;
		public var nombre:String;
		public var foto:String;
		public var estado:String;
		public var genero:Number=NaN;
		public var fecha:String;
		public var localidad:Number;
		public var localidadText:String;
		public var gps_lat:Number=NaN;
		public var gps_lon:Number=NaN;
		public var numAmigos:Number;
		public var email:String;

		public function Usuario(ob:Object=null) {
			reset();
		}
		
		private static function fromObject(ob:Object=null):Usuario {
			var r:Usuario=null;
			if (ob!=null) {
				r=new Usuario();
				r.update(ob);
			}
			return r;
		}
		public function update(ob:Object=null) {
			if (ob!=null) {
				if (ob.id!=undefined) this.id=ob.id;
				if (ob.redsocial_id!=undefined) this.redsocial_id=ob.redsocial_id;
				if (ob.redsocial_tipo!=undefined) this.redsocial_tipo=ob.redsocial_tipo;
				if (ob.nombre!=undefined) this.nombre=ob.nombre;
				if (ob.foto!=undefined) this.foto=ob.foto;
				if (ob.estado!=undefined) this.estado=ob.estado;
				if (ob.genero!=undefined) this.genero=ob.genero;
				if (ob.fecha!=undefined) this.fecha=ob.fecha;
				if (ob.localidad!=undefined) this.localidad=ob.localidad;
				if (ob.localidadText!=undefined) this.localidadText=ob.localidadText;
				if (ob.gps_lat!=undefined) this.gps_lat=ob.gps_lat;
				if (ob.gps_lon!=undefined) this.gps_lon=ob.gps_lon;
				if (ob.numAmigos!=undefined) this.numAmigos=ob.numAmigos;
				if (ob.email!=undefined) this.email=ob.email;
			}
		}
		
		private function reset() {
			id=NaN;
			redsocial_id=null;
			redsocial_tipo=NaN;
			nombre=null;
			foto=null;
			estado=null;
			genero=NaN;
			fecha=null;
			localidad=NaN;
			localidadText=null;
			gps_lat=NaN;
			gps_lon=NaN;
			numAmigos=NaN;
			email=null;
		}
		
		public static function load():Usuario {
			return Usuario.fromObject(Global.so.data.usuario);
		}
		
		public static function clear():Usuario {
			Global.so.data.usuario=null;
			Global.so.flush();
			return null;
		}

		public function save():void {
			Global.so.data.usuario=this;
			Global.so.flush();
		}
		
		
	}
	
}
