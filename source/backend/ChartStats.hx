package backend;

/**
 * D-Slice chart loading telemetry (round 3).
 *
 * Tracks how many notes a chart has, how long JSON parsing / note building took,
 * and whether the loader hit the performance target (~1,000 notes/sec, i.e. a
 * ~1k-note chart inside ~1 second).
 *
 * Supported envelope: from a tiny 1-note QA test chart up to SX-scale massive
 * charts - note containers are dynamic, nothing caps the note count.
 */
class ChartStats
{
	// ---- measured values -------------------------------------------------
	public static var songName:String = '';
	public static var difficulty:String = '';
	public static var noteCount:Int = 0;
	public static var sectionCount:Int = 0;
	public static var sustainCount:Int = 0;
	public static var parseSeconds:Float = 0;
	public static var buildSeconds:Float = 0;
	public static var parseCacheHit:Bool = false;

	// ---- envelope / target ----------------------------------------------
	/** Smallest supported chart (QA smoke test chart). */
	public static inline var MIN_NOTES:Int = 1;
	/** Soft sanity ceiling for guards only; the loader itself never truncates notes. */
	public static inline var HARD_CAP_NOTES:Int = 20000000;
	/**
	 * Throughput target (notes/sec) shown in the UI: 1,000,000 nps means a
	 * million-note parse/build pipeline finishing inside ~1 second on capable
	 * hardware. The counter measures whatever the machine actually achieves;
	 * the engine path (cache, GC window, pre-sized containers, release flags)
	 * is tuned to push that number as high as Haxe/hxcpp allows.
	 */
	public static var targetNps:Float = 1000000.0;

	public static function clear():Void
	{
		songName = '';
		difficulty = '';
		noteCount = 0;
		sectionCount = 0;
		sustainCount = 0;
		parseSeconds = 0;
		buildSeconds = 0;
		parseCacheHit = false;
	}

	/** Sums sectionNotes.length across every section of a Psych-style chart object. */
	public static function countNotes(chart:Dynamic):Int
	{
		if (chart == null) return 0;
		var sections:Array<Dynamic> = chart.notes;
		if (sections == null) return 0;
		var total:Int = 0;
		for (sec in sections)
		{
			if (sec == null) continue;
			var notes:Array<Dynamic> = sec.sectionNotes;
			if (notes != null) total += notes.length;
		}
		return total;
	}

	public static function recordParse(notes:Int, sections:Int, seconds:Float):Void
	{
		parseSeconds = Math.max(0, seconds);
		sectionCount = sections;
		// Preview loads skip the chart body (notes == []), so only overwrite the
		// note count when we actually measured a real chart.
		if (notes > 0) noteCount = notes;
	}

	public static function recordBuild(notes:Int, sustains:Int, seconds:Float):Void
	{
		buildSeconds = Math.max(0, seconds);
		sustainCount = sustains;
		if (notes > noteCount) noteCount = notes;
	}

	public static function parseNps():Float
	{
		return parseSeconds > 0.000001 ? noteCount / parseSeconds : 0;
	}

	public static function buildNps():Float
	{
		return buildSeconds > 0.000001 ? noteCount / buildSeconds : 0;
	}

	/** True when no chart was measured yet, or the build speed clears the target. */
	public static function targetMet():Bool
	{
		if (noteCount <= 0) return true;
		return buildNps() >= targetNps;
	}

	public static function targetLabel():String
	{
		if (noteCount <= 0) return 'NO CHART MEASURED';
		return targetMet() ? 'PASS' : 'BELOW TARGET';
	}

	static function fmtInt(value:Int):String
	{
		return ClientPrefs.data.numberFormat ? CoolUtil.formatMoney(value) : Std.string(value);
	}

	static function fmtSecs(secs:Float):String
	{
		return Std.string(Math.round(secs * 1000) / 1000);
	}

	static function fmtNps(nps:Float):String
	{
		return ClientPrefs.data.numberFormat ? CoolUtil.formatMoney(nps, 1) : Std.string(Math.round(nps * 10) / 10);
	}

	/** Human-readable lines used by the loading screen and the song loader substate. */
	public static function summaryLines():Array<String>
	{
		var lines:Array<String> = [];
		var title:String = songName == '' ? 'UNSELECTED SONG' : songName.toUpperCase();
		if (difficulty != '') title += '  [' + difficulty.toUpperCase() + ']';
		lines.push(title);

		if (noteCount > 0)
		{
			var noteLine:String = 'NOTES: ' + fmtInt(noteCount);
			if (sectionCount > 0) noteLine += '   SECTIONS: ' + fmtInt(sectionCount);
			if (sustainCount > 0) noteLine += '   HOLDS: ' + fmtInt(sustainCount);
			lines.push(noteLine);
			lines.push('PARSE: ' + fmtSecs(parseSeconds) + 's   BUILD: ' + fmtSecs(buildSeconds) + 's' + (parseCacheHit ? '   [CACHED PARSE]' : ''));
			lines.push('SPEED: ' + fmtNps(buildNps()) + ' nps / target ' + Std.string(Std.int(targetNps)) + ' nps - ' + targetLabel());
		}
		else
		{
			lines.push('CHART PREVIEW (notes skipped)');
		}
		return lines;
	}
}
