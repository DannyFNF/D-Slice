package states;

import backend.MusicBeatSubstate;
import backend.ChartStats;
import backend.Paths;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/**
 * Round 3 - "Song loading menu" overlay.
 *
 * Shows the selected song / difficulty plus the chart telemetry (note count,
 * parse/build seconds, notes-per-second vs the ~1,000 nps target) while a
 * crazy animated loader plays, then runs the continuation that switches into
 * the PlayState. Keeps the D-Slice purple identity.
 */
class SongLoadMenuSubState extends MusicBeatSubstate
{
	var onDone:Void->Void;
	var songLabel:String;
	var diffLabel:String;

	var panel:FlxSprite;
	var titleText:FlxText;
	var infoText:FlxText;
	var barBG:FlxSprite;
	var bar:FlxSprite;
	var arrows:Array<FlxSprite> = [];

	var clock:Float = 0;
	var elapsed:Float = 0;
	var duration:Float = 1.6;
	var finished:Bool = false;

	public function new(onDone:Void->Void, songLabel:String = '', diffLabel:String = '')
	{
		super();
		this.onDone = onDone;
		this.songLabel = songLabel;
		this.diffLabel = diffLabel;
	}

	override function create()
	{
		panel = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xCC000000);
		panel.screenCenter();
		add(panel);

		titleText = new FlxText(0, 92, FlxG.width, 'D-SLICE SONG LOADER', 34);
		titleText.setFormat(Paths.font("vcr.ttf"), 34, 0xFFD16FFF, CENTER, OUTLINE_FAST, FlxColor.BLACK);
		titleText.borderSize = 3;
		add(titleText);

		infoText = new FlxText(0, 188, FlxG.width, '', 22);
		infoText.setFormat(Paths.font("vcr.ttf"), 22, FlxColor.WHITE, CENTER, OUTLINE_FAST, FlxColor.BLACK);
		infoText.borderSize = 2;
		add(infoText);

		barBG = new FlxSprite(FlxG.width / 2 - 320, FlxG.height - 150).makeGraphic(640, 22, 0xFF141414);
		add(barBG);
		bar = new FlxSprite(barBG.x + 3, barBG.y + 3).makeGraphic(0, 16, 0xFFD16FFF);
		add(bar);

		var colors:Array<Int> = [0xFFC24B99, 0xFF00FFFF, 0xFF12FA05, 0xFFF9393F];
		for (i in 0...8)
		{
			var ar:FlxSprite = new FlxSprite();
			ar.makeGraphic(18, 18, colors[i % 4]);
			ar.x = FlxG.random.float(60, FlxG.width - 60);
			ar.y = FlxG.random.float(300, FlxG.height - 230);
			ar.alpha = 0.6;
			add(ar);
			arrows.push(ar);
		}

		refreshInfo();
		super.create();
	}

	function refreshInfo():Void
	{
		var lines:Array<String> = ChartStats.summaryLines();
		if (songLabel != '')
			lines[0] = songLabel.toUpperCase() + (diffLabel != '' ? '  [' + diffLabel.toUpperCase() + ']' : '');

		infoText.text = '';
		for (i in 0...lines.length)
		{
			if (i > 0) infoText.text += '\n';
			infoText.text += lines[i];
		}
	}

	override function update(elapsed:Float)
	{
		this.elapsed += elapsed;
		clock += elapsed;

		var p:Float = Math.min(1, this.elapsed / duration);
		bar.scale.x = 634 * p;
		bar.updateHitbox();
		var colors:Array<Int> = [0xFFD16FFF, 0xFF4FA8FF, 0xFF53FF6E, 0xFFFFB84F];
		bar.color = colors[Std.int(clock * 8) % colors.length];

		titleText.scale.set(1 + Math.sin(clock * 4) * 0.05, 1 + Math.sin(clock * 4) * 0.05);

		for (i in 0...arrows.length)
		{
			var ar:FlxSprite = arrows[i];
			ar.angle += elapsed * (80 + i * 25);
			ar.y += Math.sin(clock * 3 + i) * 24 * elapsed;
			ar.alpha = 0.35 + 0.3 * (0.5 + 0.5 * Math.sin(clock * 5 + i));
		}

		if (controls.BACK || p >= 1) finish();
		super.update(elapsed);
	}

	function finish():Void
	{
		if (finished) return;
		finished = true;
		controls.isInSubstate = false;
		close();
		if (onDone != null) onDone();
	}
}
