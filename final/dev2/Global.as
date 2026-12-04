package  {
	
	import flash.geom.Rectangle;
	import com.freshplanet.ane.AirFacebook.Facebook;
	//import pl.mateuszmackowiak.nativeANE.events.NativeDialogEvent;
	//import pl.mateuszmackowiak.nativeANE.dialogs.NativePickerDialog;
	//import pl.mateuszmackowiak.nativeANE.dialogs.support.PickerList;
	import flash.net.SharedObject;
	import flash.events.Event;
	//import pl.mateuszmackowiak.nativeANE.dialogs.NativeDatePickerDialog;
	import flash.display.Sprite;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.events.MouseEvent;
	import com.greensock.TweenNano;
	//import pl.mateuszmackowiak.nativeANE.dialogs.NativeAlertDialog;
	import flash.system.Capabilities;
	import flash.display.MovieClip;
	
	public class Global {

		// -------------------------------------- SERVIDORES --------------------------------

		//public static const server:String="XXX-XXX-XXX (private IP)";	// home
		public static const server:String="XXX-XXX-XXX (external domain)";	// server
		//public static const server:String="XXX-XXX-XXX (private IP)";	// md
		
		//public static const serverImages:String=server;		// rutas relativas
		public static const serverImages:String="";			// rutas absolutas
		
		public static const serverQR:String="XXX-XXX-XXX (external domain)";

		
		// -------------------------------------- APP ROOT --------------------------------
		
		public static var main:WeNight=null;
		public static var device:Rectangle=new Rectangle();
		
		// -------------------------------------- LOCAL STORE --------------------------------
		private static var _so:SharedObject=null;
		public static function get so():SharedObject {
			if (_so==null) {
				_so=SharedObject.getLocal("WeNight","/");
			}
			return _so;
		}
		
		// -------------------------------------- PREFERENCIAS -------------------------------
		private static var _preIntervalo:Number=1;	// default 1 hora (*60 en minutos *60 en segundos *1000 en ms)
		public static function get preIntervalo():Number {
			if (isNaN(_preIntervalo)) {
				// tratar de leerlo de "local store"
				if (Global.so.data.preIntervalo!=undefined) _preIntervalo=Global.so.data.preIntervalo;
				// si no se ha leido nada, poner default=5 (minutos)
				if (isNaN(_preIntervalo)) preIntervalo=1; // 30; // set con guardar
			}
			return _preIntervalo;
		}
		public static function set preIntervalo(value:Number):void {
			if (!isNaN(value)) {
				_preIntervalo=value;
				Global.so.data.preIntervalo=_preIntervalo;
				Global.so.flush();
			}
		}
		
		// -------------------------------------- LOGIN -------------------------------------
		public static var usuario:Usuario=null;

		// -------------------------------------- PANTALLAS ----------------------------------
		public static var amigos:Amigos=null;
		public static var lugares:Lugares=null;
		public static var eventos:Eventos=null;
		public static var promos:Promos=null;
		public static var cuenta:Cuenta=null;
		public static var buscar:Buscar=null;
		
		// --------------------------------------- MENSAJES -----------------------------------
		
		public static var modal:Boolean=false;
		
		private static var m:Mensajes=null;
		public static function get mensajes():Mensajes {
			if (Global.m==null && main!=null) {
				Global.m=new Mensajes();
				Global.m.visible=false;
				main.addChild(Global.m);
			}
			return Global.m;
		}
		
		
		// --------------------------------- FACEBOOK -------------------------------------
		
		public static const APP_ID:String = "XXX-XXX-XXX (api-key)";		// weNight
		
		public static const READ_PERMISSIONS:Array = ["public_profile", "user_friends", "email"]; // ["read_stream", "read_friendlists"];
		public static const POST_PERMISSIONS:Array = ["publish_actions"]; //["publish_stream"];
		
		public static const email_tiporedsocial:Number=0;
		public static const facebook_tiporedsocial:Number=1;
		
		private static var _facebook:Facebook=null;
		public static function get facebook():Facebook {
			if (_facebook==null) {
				trace("FACEBOOK isSupported="+Facebook.isSupported);
				if (Facebook.isSupported) {
					_facebook=Facebook.getInstance();
					_facebook.setUsingStage3D(true);
					_facebook.init(APP_ID,true);	
				}
			}
			return _facebook;
		}
		

		// --------------------------------- COMUNICACION -------------------------------------
		import flash.net.URLVariables;
		import flash.net.URLLoader;
		import flash.net.URLRequest;
		import flash.net.URLRequestMethod;
		import flash.net.URLRequestHeader;
		import flash.events.IOErrorEvent;
		import flash.net.URLRequestDefaults;
		
		private static var _respuesta:Function=null;
		private static var _error:Function=null;
		private static var _comunicando:Boolean=false;
		public static function request(ruta:String, variables:Object=null, respuesta:Function=null,  error:Function=null) {
			if (_comunicando) {
				trace("REQUEST COMUNICANDO...");
				return;
			}
			_comunicando=true;
			
			Global.mensajes.espera();
			
			var req:URLRequest=new URLRequest(Global.server+ruta);
			trace("Global.request sending to "+req.url);
			URLRequestDefaults.idleTimeout = 30000; // 30secs or any amount of time in ms
			
			// enviar datos al servidor
			var vars:URLVariables=new URLVariables();
			for (var v:String in variables) {
				//if (variables[v] is String) variables[v]="\""+variables[v]+"\"";
				vars[v]=variables[v];
				trace("  "+v+" = "+variables[v]);
			}		
			
			req.data=vars;
			req.method=URLRequestMethod.POST;
			var loader:URLLoader=new URLLoader();
			loader.dataFormat="VARIABLES"; //URLLoaderDataFormat.VARIABLES;
			_respuesta=respuesta;
			loader.addEventListener(Event.COMPLETE, requestRespuesta);
			_error=error;
			loader.addEventListener(IOErrorEvent.IO_ERROR, requestError);
			loader.load(req);
		}
		
		public static function requestFoto(ruta:String, variables:Object=null, foto:BitmapData=null, respuesta:Function=null,  error:Function=null) {
			if (_comunicando) return;
			_comunicando=true;
			
			if (foto==null) return;
			Global.mensajes.espera();
			
			// covertir foto perfil en JPG
			var stream:ByteArray = new ByteArray(); 
			foto.encode(foto.rect, new flash.display.JPEGEncoderOptions(), stream);
			
			// enviar datos al servidor
			var parametros:String="";
			for (var v:String in variables) {
				if (parametros.length!=0) parametros=parametros+"&";
				parametros=parametros+v+"="+variables[v];
			}
			// añadir parametros
			stream.position=stream.length;
			stream.writeMultiByte("__s__"+parametros,"us-ascii");
			stream.position=0;
			var bytesToSend:Number=stream.bytesAvailable;
			//trace("stream bytes "+stream.bytesAvailable);
					
			// enviar
			URLRequestDefaults.idleTimeout = 30000; // 30secs or any amount of time in ms
			var header:URLRequestHeader = new URLRequestHeader("Content-type", "application/octet-stream");
			var request:URLRequest = new URLRequest(Global.server+ruta);
			request.requestHeaders.push(header);
			request.method = URLRequestMethod.POST;
			request.data = stream;
			
			var loader:URLLoader=new URLLoader();
			_respuesta=respuesta;
			loader.addEventListener(Event.COMPLETE, requestRespuesta);
			_error=error;
			loader.addEventListener(IOErrorEvent.IO_ERROR, requestError);
			trace("Global.requestFoto sending "+bytesToSend.toString()+" bytes to "+request.url);
			loader.load(request);	
		}
		
		
		private static function requestError(e:Event=null) {
			trace("Global.request Error");
			_comunicando=false;
			Global.mensajes.ocultar();
			if (_error!=null) _error.call();
			// else ignorar error
			
		}
		private static function requestRespuesta(e:Event=null) {
			trace("Global.request Respuesta");
			_comunicando=false;
			Global.mensajes.ocultar();
			if (_respuesta!=null) {
				var loader:URLLoader=(e.target as URLLoader);
				if (loader!=null) {
					try {
						var response:Object=JSON.parse(loader.data);
					} catch(e:Error) {
						trace("JSON PARSE ERROR !!!");
						trace(loader.data);
						trace("______________________");
						requestError();
						return;
					}
					_respuesta.call(null,response);
				} else requestError();
			} // else ignorar respuesta
		}
		
		public static function requestOcupado():Boolean {
			return _comunicando;
		}

		// --------------------------------- UTILS -------------------------------------
		
		public static function traceObject(o:Object=null) {
			if (o==null) trace("object is null");
			else {
				for (var v:String in o) {
					trace("   "+v+" = "+o[v]);
				}
			}
		}
		
		public static function kmShow(km:Number=0):String {
			if (km<1) return ((km*1000).toFixed(0))+" m";
			//if (km<10) return km.toFixed(3)+" km";
			if (km<100) return km.toFixed(1)+" km";
			return km.toFixed(0)+" km";
		}
		
		public static function toGoogleMaps(lon:Number=0, lat:Number=0):String {
			trace("toGoogleMaps");
			//--------------
			//lon=39.4589847;
			//lat=-0.3821398;
			//--------------
			
			var ruta:String="https://www.google.es/maps/place/";
			
			var temp:Number;
			var ang:Number;
			var min:Number;
			var sec:Number;
			
			// enviar: maps/place/latºN+lonºE/@lat,lon,zoom
			
			// lat = N o S
			temp=lat;
			ang=Math.floor(temp);
			temp-=ang;
			temp*=60;
			min=Math.floor(temp);
			temp-=min;
			sec=temp*60;
			
			ruta+=ang+"º"+min+"'"+sec;
			if (lat<0) ruta+="\"S"; else ruta+="\"N";
			
			// lon = E o W
			temp=lon;
			if (lon<0) temp*=-1;
			ang=Math.floor(temp);
			temp-=ang;
			temp*=60;
			min=Math.floor(temp);
			temp-=min;
			sec=temp*60;
			
			if (lon<0) ruta+=""; else ruta+="+";
			ruta+=ang+"º"+min+"'"+sec;
			if (lon<0) ruta+="\"W" else ruta+="\"E";
			
			ruta+="/@"+lat+","+lon+",15z";

			trace("GOOGLE_MAPS: ");
			trace(ruta);
			
			// https://www.google.es/maps/place/39%C2%B015'51.9%22N+2%C2%B036'22.0%22W/@39.264413,-2.6061075,15z/data=!3m1!4b1!4m2!3m1!1s0x0:0x0
			// https://www.google.es/maps/@39.4589847,-0.3821398,17z
			return ruta;
		}
		
		public static function padding(text:String, len:Number=2, chr:String="0") {
			if (isNaN(len)) return text;
			while (text.length<len) text=chr+text;
			return text;
		}
		
		public static function formatFecha(fecha:Date=null):String {
			if (fecha==null) {
				fecha=new Date();
			}
			return padding(fecha.fullYear.toString(),4)+"-"+padding((fecha.month+1).toString())+"-"+padding(fecha.date.toString())+" "+padding(fecha.hours.toString())+":"+padding(fecha.minutes.toString());
			//return padding(fecha.date.toString())+"/"+padding((fecha.month+1).toString())+"/"+padding(fecha.fullYear.toString());
		}
		
		public static function parseFecha(fecha:String=null):Date {
			var r:Date=new Date();
			if (fecha!=null) {
				//var dia:Number=Number(fecha.substr(0,2));
				//var mes:Number=Number(fecha.substr(3,2));
				//var anyo:Number=Number(fecha.substr(6,4));
				//  yyyy/mm/dd HH:MM:SS
				var anyo:Number=Number(fecha.substr(0,4));				
				var mes:Number=Number(fecha.substr(5,2));
				var dia:Number=Number(fecha.substr(8,2));
				var hour:Number=Number(fecha.substr(11,2));
				var min:Number=Number(fecha.substr(14,2));
				var sec:Number=Number(fecha.substr(17,2));
				if (!isNaN(dia) && !isNaN(mes) && !isNaN(anyo)) {
					r=new Date(anyo,mes-1,dia, hour,min,sec);
				}
			}
			return r;
		}
		
		public static function showFecha(fecha:Date=null):String {
			if (fecha==null) fecha=new Date();
			// [dia semana] dia/mes
			return dsemana[fecha.day]+" "+fecha.date+"/"+(fecha.month+1);
		}
		
		public static function fechaMayorDeEdad(fecha:Date=null):Boolean {
			if (fecha==null) return false;
			return (((new Date()).time-fecha.time)>(18*365*24*60*60*1000));
		}
		
		public static var meses:Array=["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"];
		public static var dsemana:Array=["Domingo", "Lunes", "Martes", "Miercoles", "Jueves", "Viernes", "Sabado"];

		
		public static function oniOS():Boolean {
			return (Capabilities.manufacturer.indexOf("iOS") != -1);
		}
		public static function onAndroid():Boolean {
			return (Capabilities.manufacturer.indexOf("Android") != -1);
		}
		
		private static var friendIds:Array;
		public static function selectFriend(amigos:Array=null) {
			if (amigos!=null && amigos.length>0) { // tenemos amigos
				friendIds=new Array();
				var friendNames:Array=new Array();
				for each (var f:Object in amigos) {
					if (f.amigo_nombre!=undefined && f.amigo_id!=undefined) {
						friendIds.push(f.amigo_id);
						friendNames.push(f.amigo_nombre);
					}
				}
				// lanzar picker
				if (!Global.picker(friendNames,-1,selectFriendFin)) {
					trace("Simular Picker de Amigos");
					for (var i:int=0;i<friendIds.length;i++) {
						trace("   "+friendNames[i]+" ("+friendIds[i]+")");
					}
					if (friendIds.length>0) {
						trace("simular seleccionar el primero ("+friendIds[0]+")");
						selectFriendFin(0);
					}
				}
			}
		}
		private static function selectFriendFin(selected:Number) {
			if (!isNaN(selected) && selected>-1 && selected<friendIds.length) {
				// saltar al id correspondiente   friendIds[selected]
				Global.main.gotoEstado(Estado.AMIGOS_DETALLE, friendIds[selected]);
			}
		}
		
		// --------------------------------- NATIVE DIALOGS  -------------------------------------

		
		//private static var _picker:NativePickerDialog=new NativePickerDialog(0);//NativePickerDialog.IOS_PICKER_THEME);
		//private static var _pickerDate:NativeDatePickerDialog=new NativeDatePickerDialog(NativeDatePickerDialog.DEFAULT_THEME);
		//private static var _pickerDialog:NativeAlertDialog=new NativeAlertDialog(NativeAlertDialog.DEFAULT_THEME);
		//private static var _pickerlist:PickerList=null;
		//private static var _pickerClosed:Function=null;
		
		public static function picker(opciones:Array=null, selected:int=-1, closed:Function=null):Boolean {
			// propios
			var p:FPicker=new FPicker();
			p.title="Seleccionar:";
			p.data=opciones;
			p.selected=selected;
			p.closed=closed;
			p.show(Global.main);
			return true; // siempre soportado
			/*
			// nativos
			if (NativePickerDialog.isSupported) {
				_pickerClosed=closed;
				_picker.title="TituloT";
				_picker.setTitle("Titulo");
				_pickerlist = new PickerList(opciones,selected);
				_picker.dataProvider = Vector.<PickerList>([_pickerlist]);
				_picker.addEventListener(NativeDialogEvent.CLOSED,pickerClosed);
				_picker.addEventListener(NativeDialogEvent.CANCELED, dialogsDestaparFondo);
				dialogsTaparFondo();
				Global.main.stage.focus=null;
				_picker.show();
				return true;
			} else {
				trace("Global : NativeDialog not supported");
				return false;
			}
			//*/
		}
		/*
		private static function pickerClosed(event:Event) {
			dialogsDestaparFondo();
			if (_pickerClosed!=null) _pickerClosed.call(null,_pickerlist.selectedIndex);
		}
		//*/
		
		public static function pickerDate(date:Date=null, closed:Function=null):Boolean {
			// propios
			var p:FPickerDate=new FPickerDate();
			p.title="Seleccionar Fecha:";
			p.date=date;
			p.closed=closed;
			p.show(Global.main);
			return true; // siempre soportado
			/*
			// nativos
			if (NativePickerDialog.isSupported) {
				_pickerClosed=closed;
				_pickerDate.title="TituloDateT";
				_pickerDate.setTitle("TituloDate");
				_pickerDate.setMessage("MessageDate");
				_pickerDate.displayMode=NativeDatePickerDialog.DISPLAY_MODE_DATE;
				if (date!=null) _pickerDate.setDate(date)
				_pickerDate.addEventListener(NativeDialogEvent.CLOSED, pickerDateClose);
				dialogsTaparFondo();
				Global.main.stage.focus=null;
				_pickerDate.show();
				return true;
			} else {
				trace("Global : NativeDialog not supported");
				return false;
			}
			//*/
		}
		/*
		private static function pickerDateClose(event:Event) {
			dialogsDestaparFondo();
			if (_pickerClosed!=null) _pickerClosed.call(null,_pickerDate.date);
		}
		//*/
		
		public static function pickerDialog(mensaje:String=null, opciones:Array=null, closed:Function=null) {
			// propios
			var p:FPickerDialog=new FPickerDialog();
			p.title=mensaje;
			p.data=opciones;
			p.closed=closed;
			p.show(Global.main);
			return true;	// siempre soportado
			/*
			// nativos
			if (NativePickerDialog.isSupported) {
				var botones:Vector.<String>=new Vector.<String>();
				for each (var opcion:String in opciones)
					botones.push(opcion);
				
				_pickerClosed=closed;
				
				_pickerDialog.addEventListener(NativeDialogEvent.CLOSED, pickerDialogClosed);
				_pickerDialog.addEventListener(NativeDialogEvent.CANCELED, dialogsDestaparFondo);
				_pickerDialog.setMessage(mensaje);
				_pickerDialog.setTitle("");
				_pickerDialog.buttons=botones;
				
				dialogsTaparFondo();
				Global.main.stage.focus=null;
				
				_pickerDialog.show(false);
				//NativeAlertDialog.showAlert(mensaje,"",botones,pickerDialogClosed,false);
				
				return true;
			} else {
				trace("Global : NativeDialog not supported");
				return false;
			}
			//*/
		}
		/*
		private static function pickerDialogClosed(event:Event) {
			dialogsDestaparFondo();
			if (_pickerClosed!=null) _pickerClosed.call(null,event.index);
		}
		//*/
		
		
		private static var dialogsTapa:Sprite=null;
		private static function dialogsTaparFondo() {
			if (!Global.oniOS()) return; // solo en iOS
			if (dialogsTapa==null) {
				dialogsTapa=new Sprite();
				dialogsTapa.graphics.beginFill(0xFFFFFF,1);
				dialogsTapa.graphics.drawRect(0,0,Global.device.width,Global.device.height*0.5);
				dialogsTapa.x=0;
				dialogsTapa.y=Global.device.height*0.5;
			}
			if (dialogsTapa!=null) {
				Global.main.addChild(dialogsTapa);
			}
		}
		private static function dialogsDestaparFondo(e:Object=null) {
			if (dialogsTapa!=null && dialogsTapa.parent!=null) dialogsTapa.parent.removeChild(dialogsTapa);
		}
		
		// ------------------------------------------------------------------------ IMAGE ROLL UTILS
		import flash.events.MediaEvent;
		import flash.events.IOErrorEvent;
		import flash.media.MediaPromise;
		import flash.utils.IDataInput;
		import flash.events.IEventDispatcher;
		import flash.display.Loader;
		import flash.display.LoaderInfo;
		import jp.shichiseki.exif.ExifLoader;
		import jp.shichiseki.exif.ExifInfo;
		import jp.shichiseki.exif.*;
		import flash.utils.ByteArray;
		import flash.display.BitmapData;
		import flash.display.Bitmap;
		import flash.geom.Matrix;
		import flash.media.CameraRoll;
		
		private static var imageWidth:Number=800;
		private static var imageHeight:Number=600;
		private static var imageCallback:Function=null;
		private static var imagePromise:MediaPromise=null
		private static var dataSource:IDataInput=null;
		private static var exif:ExifInfo=null;
		
		public static function cameraBrowse(functionCallback:Function=null, imageWidth:Number=800, imageHeight:Number=600):Boolean {
			if (functionCallback==null) return false;
			imageCallback=functionCallback;
			
			var cameraRoll:CameraRoll = new CameraRoll();
			if(CameraRoll.supportsBrowseForImage) 
			{
				cameraRoll.addEventListener(MediaEvent.SELECT, loadFilePromise); 
				cameraRoll.browseForImage(); 
				return true;
			} else {
				trace("Global : CameraRoll BrowseForImage not supported");
				return false;
			}
		}
		
		private static function loadFilePromise(e:MediaEvent) {
			if (e!=null) {
				Global.mensajes.espera();
				
				// cargar la imagen real ya mismo (para tener exif)
				Global.imagePromise = e.data; // guardar referencia para cargar bitmap despues 
				Global.dataSource=Global.imagePromise.open();
				if( Global.imagePromise.isAsync )
				{
					trace( "Global : Asynchronous media promise." );
					var eventSource:IEventDispatcher = Global.dataSource as IEventDispatcher;            
					eventSource.addEventListener( Event.COMPLETE, Global.readMediaDataPreview ); 
					//l.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, ignore);
				} else {
					trace( "Global : Synchronous media promise." );
					Global.readMediaDataPreview();
				}
			}
		}
		private static function readMediaDataPreview(e:Event=null):void
        {
			trace("Global : mediaDataPreview");
			var eventSource:IEventDispatcher = Global.dataSource as IEventDispatcher;            
			eventSource.removeEventListener( Event.COMPLETE, readMediaDataPreview );
	
			// THIS PART IS READING JFIF DATA:
				  var data:ByteArray = new ByteArray();
				  Global.dataSource.readBytes( data );
				  Global.exif = new ExifInfo(data);
				  //var orientacion:String=Global.getOrientation(Global.exif.ifds.primary);
				  
			// cargar (en paralelo) vista local
			var l:Loader=new Loader();
			l.contentLoaderInfo.addEventListener(Event.COMPLETE, Global.dataFotoAjustar);
			l.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, Global.dataFotoAjustarError);
			// iniciar la carga tras un frame
			//l.loadFilePromise(Global.imagePromise);
			import com.greensock.TweenNano;
			TweenNano.delayedCall(0.1,l.loadFilePromise,[Global.imagePromise]);
		}
		private static function dataFotoAjustarError(e:IOErrorEvent) {
			trace("Global : error cargando mediaPromiseFile");
			trace("Global : "+e.text);
			dataFotoAjustarFin(null);
		}
		
		private static function dataFotoAjustar(e:Event) {
			var bmd:BitmapData=null;
			var bm:Bitmap=(e.target as LoaderInfo).content as Bitmap;
			if (bm!=null) {
				var orientacion:String="UNKNOWN";
				if (Global.exif!=null && Global.exif.ifds!=null && Global.exif.ifds.primary!=null)
					orientacion=Global.getOrientation(Global.exif.ifds.primary);
			    trace("Global : Orientacion="+orientacion);
			  
			  	// girar
				var matGirar:Matrix=new Matrix();
				switch(orientacion) {
					case "ROTATED_RIGHT":
						bmd=new BitmapData(bm.bitmapData.height,bm.bitmapData.width);
						matGirar.rotate(-Math.PI*0.5);
						matGirar.ty=bmd.height;
						bmd.draw(bm.bitmapData,matGirar,null,null,null,true);
					break;
					case "ROTATED_LEFT":
						bmd=new BitmapData(bm.bitmapData.height,bm.bitmapData.width);
						matGirar.rotate(Math.PI*0.5);
						matGirar.tx=bmd.width;
						bmd.draw(bm.bitmapData,matGirar,null,null,null,true);
					break;
					case "UPSIDE_DOWN":
						bmd=new BitmapData(bm.bitmapData.width,bm.bitmapData.height);
						matGirar.rotate(Math.PI);
						matGirar.tx=bmd.width;
						matGirar.ty=bmd.height;
						bmd.draw(bm.bitmapData,matGirar,null,null,null,true);
					break;
					case "NORMAL":
					case "UNKNOWN":
					default:
						bmd=bm.bitmapData.clone();
					break;
				}
				
				// escalar
				// imageWidth  imageHeight
				var bt:BitmapData;
				var matEscala:Matrix=new Matrix();
				if (bmd.height>bmd.width) {
					// alta
					matEscala.scale(imageHeight/bmd.width,imageWidth/bmd.height);
					bt=new BitmapData(imageHeight,imageWidth);
					bt.draw(bmd,matEscala,null,null,null,true);
				} else {
					// ancha
					matEscala.scale(imageWidth/bmd.width,imageHeight/bmd.height);
					bt=new BitmapData(imageWidth,imageHeight);
					bt.draw(bmd,matEscala,null,null,null,true);
				}
				bmd=bt;
				Global.dataFotoAjustarFin(bmd);
				bm.bitmapData.dispose();
			}
			bm=null;
		}
		private static function dataFotoAjustarFin(bmd:BitmapData=null) {
			Global.mensajes.ocultar();
			if (Global.imageCallback!=null && bmd!=null) {
				Global.imageCallback.call(null,bmd);
			}
		}
		
		
		
		
		private static function getOrientation(ifd:IFD):String{
			  var str:String = "";
			  for (var entry:String in ifd) {
						if(entry == "Orientation"){
								str = ifd[entry];
						}
			  }
			  switch(str){
						case "1": //normal
								  str = "NORMAL";
						break;
						case "3": //rotated 180 degrees (upside down)
								  str = "UPSIDE_DOWN";
						break;
						case "6": //rotated 90 degrees CW
								  str = "ROTATED_LEFT"
						break;
						case "8": //rotated 90 degrees CCW
								  str = "ROTATED_RIGHT"
						break;
						default:
						case "9": //unknown
								  str = "UNKNOWN"
						break;
			  }
			  return str;
		}
		
		// ------------------------------------------------------------------ MOSTRAR IMAGEN A FULLSCREEN
		public static function ampliarFoto(e:Event=null) {
			if (e!=null) {
				var f:Bitmap=null;
					
				trace("Ampliar Foto : "+e.target);	// loader o MovieClip
				f=e.target as Bitmap;
				if (f==null) {
					trace("  from loader?");
					// intentar cargado desde loader
					var l:Loader=e.target as Loader;
					if (l!=null) f=l.content as Bitmap;	
				} 
				
				if (f==null) {
					trace("  from bitmap?");
					// intentar cargar desde bitmap
					var m:MovieClip=e.target as MovieClip;
					if (m!=null) f=m.getChildAt(0) as Bitmap;
				}
				
				trace("  = "+f);
				if (f!=null) {
					// mostrar a fullscreen
					var full:MovieClip=new MovieClip();
					// centrar fondo
					full.x=Global.device.left;
					full.y=Global.device.top;
					full.graphics.beginFill(0,0.5);
					//full.graphics.lineStyle(3,0xFF0000);
					full.graphics.drawRect(0,0,Global.device.width,Global.device.height);
					// evento eliminar
					full.addEventListener(MouseEvent.CLICK, Global.ampliarFotoFin );
					// copiar bitmap
						var bm:Bitmap=new Bitmap(f.bitmapData,"auto",true);
						// ajustar al ancho
						bm.width=full.width;
						bm.scaleY=bm.scaleX;
						bm.x=0; bm.y=(full.height-bm.height)*0.5;
						// si sobrepasa al alto...
						if (bm.height>full.height) {
							// ajustar al alto
							bm.height=full.height;
							bm.scaleX=bm.scaleY;
							bm.y=0; bm.x=(full.width-bm.width)*0.5;
						}
						full.addChild(bm);
					// mostrar (on top)
					Global.main.addChild(full);
				}
			}
		}
		private static function ampliarFotoFin(e:Event=null) {
			var full:MovieClip=e.target as MovieClip;
			full.removeEventListener(MouseEvent.CLICK, ampliarFotoFin );
			full.parent.removeChild(full);
		}
		
		// ------------------------------------------------------------------ GEO-LOCATION
		
		import flash.sensors.Geolocation; 
		import flash.events.GeolocationEvent;
		import flash.utils.Timer;
		
		private static var geo:Geolocation=null;
		private static var _gps_lon:Number=NaN;
		private static var _gps_lat:Number=NaN;
		private static var _gps_ms:Number=60000;
		public static function gpsInit(ms:Number=60000) {	// 4et refresh time (60000ms=1min)		
			if (Geolocation.isSupported) {
				if (Global.geo==null) {
					Global.geo = new Geolocation();
					geo.addEventListener(GeolocationEvent.UPDATE, onGeoUpdate);
				}
				Global._gps_ms=ms;
				geo.setRequestedUpdateInterval(10);	// quick update to get first coordinates
			}
		}
		private static function onGeoUpdate(e:GeolocationEvent):void{
			if (isNaN(Global._gps_lon) || isNaN(Global._gps_lat)) {
				// aun no tenemos coordenadas reales
				if (!isNaN(e.longitude) && !isNaN(e.latitude)) {
					// recibimos coordenadas (las primeras)
					// bajar ritmo de actulizacion
					geo.setRequestedUpdateInterval(Global._gps_ms);
				} // else mantener ritmo rapido, hasta tener primeras coordenadas
			}
			Global._gps_lon=e.longitude;
			Global._gps_lat=e.latitude;
		}
		public static function get gps_lon():Number {
			if (Global.geo!=null && !Global.geo.muted) {
				return Global._gps_lon;
			} else if (Global.usuario!=null) {
				return Global.usuario.gps_lon;
			} else {
				return NaN;
			}
		}
		public static function get gps_lat():Number {
			if (Global.geo!=null && !Global.geo.muted)
				return Global._gps_lat;
			else if (Global.usuario!=null)
				return Global.usuario.gps_lat;
			else
				return NaN;
		}
		public static function gps_on(alertar:Boolean=true):Boolean {
			if (Global.geo!=null && !Global.geo.muted) {
				// se tiene gps, y con permiso (!muted)
				return true;
			} else {
				// no se tiene gps, o sin permiso (muted)
				if (alertar) Global.mensajes.alerta("weNight necesita acceder a su GPS.\nActivelo y vuelva a intentarlo.");
				return false;
			}
		}
		
		// ------------------------------------------------------------------ AUTO-REFRESH
		private static var autoRefreshTimer:Timer=new Timer(Global.preIntervalo);	// default 60 minutos (*60=segundos *1000=milisegundos)
		public static function autoRefreshInit(intervalo:Number=NaN) {
			if (isNaN(intervalo)) {
				// tratar de leerlo de preferencias
				intervalo=Global.preIntervalo;
			} else {
				// si tengo nuevo intervalo, guardarlo como preferencias
				Global.preIntervalo=intervalo;
			}
			// iniciar timer
			autoRefreshTimer.stop();
			autoRefreshTimer.reset();
			autoRefreshTimer.delay=intervalo*(60*60*1000);	// intervalo en horas *60=segundos *1000=milisegundos
			autoRefreshTimer.addEventListener(TimerEvent.TIMER, autoRefreshTick);
			Global.main.stage.addEventListener(MouseEvent.MOUSE_MOVE, autoRefreshReset);
			autoRefreshTimer.start();
		}
		private static function autoRefreshTick(e:Event=null) {
			if (!autoRefreshTimer.running) return;	// ignorar si el timer se paró (esperando por ocupado)
			trace("<<<<< auto-refresh >>>>>");
			if (Global.requestOcupado()) TweenNano.delayedCall(1,autoRefreshTick);	// si ocupado, esperar (el refresh no es tan importante)
			else Global.main.refresh();
		}
		public static function autoRefreshStop() {
			autoRefreshTimer.stop();
		}
		public static function autoRefreshReset(e:Event=null) {
			autoRefreshTimer.stop();
			autoRefreshTimer.reset();
			autoRefreshTimer.start();
			//trace("------ refresh reset -----");
		}
		
		// ----------------------------------------------------------------------


	}
	
}
