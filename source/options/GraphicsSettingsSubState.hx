package options;

import flixel.system.scaleModes.RatioScaleMode;
import mikolka.funkin.custom.mobile.MobileScaleMode;
import objects.Character;
import options.Option;
import states.PlayState;

class GraphicsSettingsSubState extends BaseOptionsMenu
{
	var antialiasingOption:Int;
	var boyfriend:Character = null;
	var fpsOption:Option;
	var syncOption:Option;

	public function new()
	{
		title = Language.getPhrase('graphics_menu', 'Graphics Settings');
		rpcTitle = 'Graphics Settings Menu'; //for Discord Rich Presence

		boyfriend = new Character(840, 170, 'bf', true);
		boyfriend.setGraphicSize(Std.int(boyfriend.width * 0.75));
		boyfriend.updateHitbox();
		boyfriend.dance();
		boyfriend.animation.finishCallback = function (name:String) boyfriend.dance();
		boyfriend.visible = false;

		//I'd suggest using "Low Quality" as an example for making your own option since it is the simplest here
		var option:Option = new Option('Low Quality', //Name
			'If checked, disables some background details,\ndecreases loading times and improves performance.', //Description
			'lowQuality', //Save data variable name
			BOOL); //Variable type
		addOption(option);

		var option:Option = new Option('Anti-Aliasing', //Name
			'If unchecked, disables anti-aliasing, increases performance\nat the cost of sharper visuals.', //Description
			'antialiasing',
			BOOL);
		option.onChange = onChangeAntiAliasing; //Changing onChange is only needed if you want to make a special interaction after it changes the value
		addOption(option);
		antialiasingOption = optionsArray.length-1;

		var option:Option = new Option('Shaders', //Name
			"If unchecked, disables shaders.\nIt's used for some visual effects, and also CPU intensive for weaker " + Main.platform + ").", //Description
			'shaders',
			BOOL);
		addOption(option);

		var option:Option = new Option('WiggleEffect <-> GlitchEffect', //Name
			"If checked, WiggleEffect and GlitchEffect will be swapped. It's for vs dave and bambi mods.", //Description
			'swapGlitchWiggle',
			BOOL);
		addOption(option);

		var option:Option = new Option('Note Shaders', //Name
			"If unchecked, disables note shaders.\nPlease use the noteSkin older than psych v0.6.x!", //Description
			'noteShaders',
			BOOL);
		addOption(option);

		option = new Option('Wide Screen Mode',
			'If checked, The game will stetch to fill your whole screen. (WARNING: Can result in bad visuals & break some mods that resizes the game/cameras)',
			'wideScreen', BOOL);
		option.onChange = () -> MobileScaleMode.enabled = ClientPrefs.data.wideScreen;
		addOption(option);

		#if MULTITHREADED_LOADING
		var option:Option = new Option('Multi-Threaded Caching', //Name
			"If checked, enables multithreaded loading, which improves loading times but with a low chance for the game to freeze while loading a song.", //Description
			'cacheOnCPU',
			BOOL);
		addOption(option);
		#end
		
		var option:Option = new Option('GPU Caching', //Name
			"If checked, allows the GPU to be used for caching textures,\ndecreasing RAM usage. Don't turn this on if you have a shitty Graphics Card.", //Description
			'cacheOnGPU',
			BOOL);
		addOption(option);

		#if sys
		var option:Option = new Option('VSync', //Name
			'If checked, it enables VSync, fixing any screen tearing\nat the cost of capping the FPS to screen refresh rate.',
			'vsync',
			BOOL);
		option.onChange = onChangeVSync;
		addOption(option);
		syncOption = option;
		#end

		#if STRICT_LOADING_SCREEN
		var option:Option = new Option('Strict Loading Screen', //Name
			"If checked, the game will unload the UI assets first, and then preload the song data (useful for low-memory devices)", //Description
			'strictLoadingScreen',
			BOOL);
		addOption(option);
		#end

		#if !html5 //Apparently other framerates isn't correctly supported on Browser? Probably it has some V-Sync shit enabled by default, idk
		var option:Option = new Option('Framerate',
			"Pretty self explanatory, isn't it?",
			'framerate',
			INT);
		addOption(option);

		final refreshRate:Int = FlxG.stage.application.window.displayMode.refreshRate;
		option.minValue = 10;
		option.maxValue = 1000;
		option.defaultValue = Std.int(FlxMath.bound(refreshRate, option.minValue, option.maxValue));
		option.displayFormat = '%v FPS';
		option.onChange = onChangeFramerate;
		fpsOption = option;
		#end

		// ===== D-Slice NAI: Rendering / Performance Graphics Options =====
			
        var option:Option = new Option('PLEASE README!', //Name
			"This rendering mode is not working at the moment\nwe will have functionality in the future.", //Description
			'readme', //Save data variable name
			STRING,
			['!!']); //Variable type
		addOption(option);

		var option:Option = new Option('Rendering Mode',
			"Android: one-tap render of the current song to MP4 with the original song audio; no ffmpeg required.\nWindows/Linux keep the ffmpeg renderer. While active, a \"Rendering mode\" label shows next to the FPS counter.",
			'renderMode',
			BOOL);
		addOption(option);

		option = new Option('Bitrate',
			"Bitrate is the amount of video data recorded per second.\nHigher bitrate = clearer video but a bigger file;\nlower bitrate = smaller file but less clear video.\nRange: 5 (lowest) to 15 (highest).",
			'renderBitrate',
			INT);
		option.minValue = 5;
		option.maxValue = 15;
		option.changeValue = 1;
		option.scrollSpeed = 10;
		option.decimals = 0;
		option.displayFormat = '%v Mbps';
		addOption(option);

		option = new Option('Render Speed',
			"Default = normal rendering speed, not rushed.\nFast = moderately faster rendering, in steps.\nFastest = fastest possible step-up rendering speed.",
			'renderSpeed',
			STRING,
			['Default', 'Fast', 'Fastest']);
		addOption(option);

		option = new Option('Fake RAM Usage',
			"If checked, use the Fake RAM value below on the RAM status bar.\nIf unchecked, the game shows its REAL current RAM usage.\nThe engine's actual memory usage never changes.",
			'fakeRamEnabled',
			BOOL);
		addOption(option);

		option = new Option('Fake RAM Value',
			"Fake RAM number shown only when Fake RAM Usage is enabled.\nThe engine's REAL RAM usage does not increase with this value.\nLeft arrow = decrease, Right arrow = increase; hold Right to keep ramping up.\nMinimum 1 MB, maximum 500 GB; automatically switches MB to GB at 1024 MB.",
			'fakeRamMB',
			INT);
		option.minValue = 1;
		option.maxValue = 512000; // 500 GB in MB (500 * 1024)
		option.changeValue = 1;
		option.scrollSpeed = 4000; // ramp fast while holding the right arrow
		option.decimals = 0;
		option.formatCallback = formatFakeRam;
		addOption(option);

		option = new Option('More Optimization',
			"If checked, the game runs smoother, loads notes faster,\nand enters songs with the fastest possible note loading.",
			'moreOptimization',
			BOOL);
		addOption(option);

		option = new Option('Fast Loading Screen',
			"If checked, the song loading screen finishes noticeably faster when entering a song.",
			'fastLoadingScreen',
			BOOL);
		addOption(option);

		option = new Option('BG & Character',
			"If unchecked, the whole stage background and every character are hidden.\nOnly the notes and the UI stay on screen.",
			'bgCharacterVisible',
			BOOL);
		option.onChange = onBgCharacterToggle;
		addOption(option);

		super();
		insert(1, boyfriend);
	}

	// Formats the fake RAM value with an auto MB -> GB unit switch at 1024 MB
	function formatFakeRam():String
	{
		var mb:Int = ClientPrefs.data.fakeRamMB;
		if (mb >= 1024)
			return Std.int(Math.floor(mb / 1024.0)) + " GB";
		return mb + " MB";
	}

	function onBgCharacterToggle()
	{
		if (PlayState.instance != null)
			PlayState.instance.applyBgCharacterVisibility();
	}

	function onChangeAntiAliasing()
	{
		for (sprite in members)
		{
			var sprite:FlxSprite = cast sprite;
			if(sprite != null && (sprite is FlxSprite)) {
				sprite.antialiasing = ClientPrefs.data.antialiasing;
			}
		}
	}

	function onChangeFramerate()
	{
		fpsOption.scrollSpeed = interpolate(30, 1000, (holdTime - 0.5) / 5, 3);
		if(ClientPrefs.data.framerate > FlxG.drawFramerate)
		{
			FlxG.updateFramerate = ClientPrefs.data.framerate;
			FlxG.drawFramerate = ClientPrefs.data.framerate;
		}
		else
		{
			FlxG.drawFramerate = ClientPrefs.data.framerate;
			FlxG.updateFramerate = ClientPrefs.data.framerate;
		}
	}
	
	#if sys
	function onChangeVSync()
	{
		var file:String = StorageUtil.rootDir + "vsync.txt";
		if(FileSystem.exists(file))
			FileSystem.deleteFile(file);
		File.saveContent(file, Std.string(syncOption.getValue()));
		FlxG.stage.application.window.vsync = syncOption.getValue();
	}
	#end

	override function changeSelection(change:Float, usePrecision:Bool = false) 
	{
		super.changeSelection(change,usePrecision);
		boyfriend.visible = (antialiasingOption == curSelected);
	}
}
