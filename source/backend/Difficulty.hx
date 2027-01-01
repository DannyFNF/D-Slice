package backend;

class Difficulty
{
	public static final defaultList:Array<String> = [
		'Easy',
		'Normal',
		'Hard'
	];
	private static final defaultDifficulty:String = 'Normal'; //The chart that has no postfix and starting difficulty on Freeplay/Story Mode

	public static var list:Array<String> = [];

	inline public static function getFilePath(num:Null<Int> = null)
	{
		if(num == null) num = PlayState.storyDifficulty;

		var filePostfix:String = list[num];
		if(filePostfix != null && Paths.formatToSongPath(filePostfix) != Paths.formatToSongPath(defaultDifficulty))
			filePostfix = '-' + filePostfix;
		else
			filePostfix = '';
		return Paths.formatToSongPath(filePostfix);
	}

	inline public static function loadFromWeek(week:WeekData = null)
	{
		if(week == null) week = WeekData.getCurrentWeek();

		var diffStr:String = week.difficulties;
		if(diffStr != null && diffStr.length > 0)
		{
			var diffs:Array<String> = diffStr.trim().split(',');
			var i:Int = diffs.length - 1;
			while (i > 0)
			{
				if(diffs[i] != null)
				{
					diffs[i] = diffs[i].trim();
					if(diffs[i].length < 1) diffs.remove(diffs[i]);
				}
				--i;
			}

			if(diffs.length > 0 && diffs[0].length > 0)
				list = diffs;
		}
		else resetList();
	}

	inline public static function resetList()
	{
		list = defaultList.copy();
	}

	// Round 3: arbitrary difficulty names (e.g. qa, sx, ...) are accepted,
	// compared case-insensitively and merged without dropping unknown tiers.
	public static function normalize(name:String):String
	{
		return name == null ? '' : name.trim().toLowerCase();
	}

	public static function exists(name:String):Bool
	{
		for (d in list) if (normalize(d) == normalize(name)) return true;
		return false;
	}

	public static function mergeList(extras:Array<String>):Void
	{
		if (extras == null) return;
		for (name in extras)
		{
			if (name == null || name.trim().length == 0) continue;
			if (!exists(name)) list.push(name.trim());
		}
	}

	/** Sort rank: known tiers first, custom tiers (qa, sx, ...) after, alphabetically later. */
	public static function rank(name:String):Int
	{
		switch (normalize(name))
		{
			case 'easy': return 0;
			case 'normal', '': return 1;
			case 'hard': return 2;
			default: return 10 + name.length;
		}
	}

	inline public static function copyFrom(diffs:Array<String>)
	{
		list = diffs.copy();
	}

	inline public static function getString(?num:Null<Int> = null, ?canTranslate:Bool = true):String
	{
		var diffName:String = list[num == null ? PlayState.storyDifficulty : num];
		if(diffName == null) diffName = defaultDifficulty;
		return canTranslate ? Language.getPhrase('difficulty_$diffName', diffName) : diffName;
	}

	inline public static function getDefault():String
	{
		return defaultDifficulty;
	}
}