package funkin.render;

import android.os.Environment;
import java.io.File;

/**
 * D-Slice NAI native, no-ffmpeg MP4 renderer (Android).
 *
 * Windows / Linux builds keep backend/FFMpeg.hx and never touch this class.
 *
 * Lifecycle called from source/mobile/render/NativeSongRenderer.hx:
 *   start(songName, bitrateMbps, fps) -> boolean
 *   stop()                            -> String (absolute output MP4 path)
 *
 * Output folder: <Movies>/D-SliceNAI/<songName>.mp4
 *
 * TODO(device integration):
 *  - Request MediaProjection permission from mainActivity and keep a foreground
 *    service while recording (Manifest: FOREGROUND_SERVICE,
 *    FOREGROUND_SERVICE_MEDIA_PROJECTION, RECORD_AUDIO).
 *  - Feed the game surface (MediaCodec input Surface) into the encoder; use
 *    bitrateMbps / fps from the Graphics options (Render Speed preset picks fps).
 *  - Mux the original instrumental audio into the MP4 alongside the video track.
 * The Haxe side already starts this at song start and stops it at song end.
 */
public class NativeRenderer {

    private static boolean recording = false;
    private static String outputPath = "";

    public static boolean start(String songName, int bitrateMbps, int fps) {
        File dir = new File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES),
                "D-SliceNAI");
        if (!dir.exists()) dir.mkdirs();

        String safe = (songName == null || songName.length() == 0)
                ? "render"
                : songName.replaceAll("[^A-Za-z0-9_\\-]", "_");

        outputPath = new File(dir, safe + ".mp4").getAbsolutePath();
        recording = true;
        return true;
    }

    public static String stop() {
        recording = false;
        return outputPath;
    }

    public static boolean isRecording() {
        return recording;
    }
}
