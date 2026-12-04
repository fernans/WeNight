package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.net.FileReference;
	import flash.net.FileFilter;
	import flash.display.Loader;
	import flash.net.URLLoader;
	import flash.utils.ByteArray;
	import flash.net.URLRequest;
	import flash.net.URLRequestMethod;
	import flash.net.URLRequestHeader;
	
	public class enviarPost extends MovieClip {
		
		 
		private var _loadFile:FileReference=null;
		
		public function enviarPost() {
			// constructor code
			bOpen.addEventListener(MouseEvent.CLICK, abrir);
			bEnviar.addEventListener(MouseEvent.CLICK, enviar);
		}
		
		private function abrir(e:Event=null) {
			_loadFile = new FileReference();
			_loadFile.addEventListener(Event.SELECT, selectHandler);
			var fileFilter:FileFilter = new FileFilter("Images: (*.jpeg, *.jpg)", "*.jpeg; *.jpg");
			_loadFile.browse([fileFilter]);
		}
		
		private function selectHandler(event:Event):void {
			_loadFile.removeEventListener(Event.SELECT, selectHandler);
			// ... display the progress bar for the loading operation ...
			_loadFile.addEventListener(Event.COMPLETE, loadCompleteHandler);
			_loadFile.load();
		}
		
		private function loadCompleteHandler(event:Event):void {
			_loadFile.removeEventListener(Event.COMPLETE, loadCompleteHandler);
			tFile.text=_loadFile.name;
			// _loadFile.data; // tengo los bytes del archivo
		}
		
		
		private function enviar(e:Event=null) {
			var stream:ByteArray = new ByteArray();
			_loadFile.data.position=0;
			stream.writeBytes(_loadFile.data);
			
			// añadir parametros
			var parametros:String=tParametros.text;
			stream.position=stream.length;
			stream.writeMultiByte("__s__"+parametros,"us-ascii");
			stream.position=0;
			
			// enviar
			var header:URLRequestHeader = new URLRequestHeader("Content-type", "application/octet-stream");
			var request:URLRequest = new URLRequest(tPHP.text);
			request.requestHeaders.push(header);
			request.method = URLRequestMethod.POST;
			request.data = stream;
			var loader:URLLoader=new URLLoader();
			loader.load(request);
		}
		
	}
	
}
