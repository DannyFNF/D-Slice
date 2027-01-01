package mobile.render;

import backend.ClientPrefs;

#if android
import lime.system.JNI;
import mobile.external.android.JNIUtil;
#end

/**
 * D-Slice NAI native song renderer (no external ffmpeg binary).
 *
 * Desktop (Windows / Linux) keeps the original ffmpeg renderer untouched.
 * On Android this bridges to the on-device encoder (funkin/render/NativeRenderer)
 * so a song can be rendered straight to an MP4 with the original instrumental audio.
 *
 * Bitrate (5..15 Mbps) and Render Speed (Default / Fast / Fastest) chosen in
 * Options -> Graphics are passed straight to the recorder.
 */
class NativeSongRenderer
{
	#if android
	public static var recording:Bool = false;
	public static var lastOutput:String = "";

	/** True only when the Graphics "Rendering Mode" switch is on (Android). */
	public static function active():Bool
		return ClientPrefs.data.renderMode;

	/**
	 * Starts rendering the given song.
	 * @param songName  Song title, used for the output file name.
	 * @param bitrateMbps  Video bitrate from the Bitrate option (5..15).
	 * @param speed  Render Speed: Default / Fast / Fastest.
	 * @return true when the recorder accepted the request.
	 */
	public static function start(songName:String, bitrateMbps:Int, speed:String):Bool
	{
		if (!active()) return false;

		var m:Null<Dynamic> = JNIUtil.createStaticMethod(
			'funkin/render/NativeRenderer', 'start', '(Ljava/lang/String;II)Z');
		if (m == null) return false;

		// Render Speed -> target capture frame rate preset
		var fps:Int = switch (speed) {
			case "Fast": 45;
			case "Fastest": 60;
			default: 30;
		};

		try {
			recording = cast m(songName, bitrateMbps, fps);
		} catch (e:Dynamic) {
			recording = false;
		}
		return recording;
	}

	/** Stops recording and returns the absolute output MP4 path ("" if none). */
	public static function stop():String
	{
		if (!recording) return "";
		var m:Null<Dynamic> = JNIUtil.createStaticMethod(
			'funkin/render/NativeRenderer', 'stop', '()Ljava/lang/String;');
		if (m == null) {
			recording = false;
			return "";
		}
		lastOutput = cast m();
		recording = false;
		return lastOutput;
	}
	#else

	/** Desktop stub: the native renderer does not run here; ffmpeg renderer is used instead. */
	public static function active():Bool return false;
	public static function start(_songName:String, _bitrateMbps:Int, _speed:String):Bool return false;
	public static function stop():String return "";
	#end
}
