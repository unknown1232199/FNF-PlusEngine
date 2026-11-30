package shaders;

enum abstract ShaderQuality(Int) from Int to Int
{
	var MINIMUM = 0;
	var LOW = 1;
	var MEDIUM = 2;
	var HIGH = 3;
	var ULTRA = 4;
}

/**
 * Shared controls for shader implementations.
 *
 * Percentage controls visual strength only. Quality is a separate execution
 * profile that individual shaders can use for their own optimizations.
 * A shader remains enabled at 0 percent; its implementation decides how to
 * preserve any baseline output while applying the requested strength.
 */
class ShaderOptimization
{
	public static var percentage(default, set):Float = 100;
	public static var quality(default, set):ShaderQuality = ShaderQuality.HIGH;

	static var shaderQualities:Map<String, ShaderQuality> = new Map<String, ShaderQuality>();

	static function set_percentage(value:Float):Float
	{
		if (Math.isNaN(value))
			value = 100;

		percentage = clamp(value, 0, 100);
		return percentage;
	}

	static function set_quality(value:ShaderQuality):ShaderQuality
	{
		quality = clampQuality(value);
		return quality;
	}

	public static function applySettings(percentageValue:Float, qualityName:String):Void
	{
		percentage = percentageValue;
		quality = switch (qualityName != null ? qualityName.toLowerCase() : 'high')
		{
			case 'minimum': ShaderQuality.MINIMUM;
			case 'low': ShaderQuality.LOW;
			case 'medium': ShaderQuality.MEDIUM;
			case 'ultra': ShaderQuality.ULTRA;
			default: ShaderQuality.HIGH;
		};
	}

	public static function setShaderQuality(shaderName:String, value:ShaderQuality):Void
	{
		if (shaderName == null || shaderName.length == 0)
			return;

		shaderQualities.set(shaderName, clampQuality(value));
	}

	public static function clearShaderQuality(shaderName:String):Void
	{
		if (shaderName != null)
			shaderQualities.remove(shaderName);
	}

	public static function getShaderQuality(shaderName:String):ShaderQuality
	{
		if (shaderName != null && shaderQualities.exists(shaderName))
			return shaderQualities.get(shaderName);

		return quality;
	}

	/**
	 * Applies the global visual percentage to an effect's own strength.
	 * This does not disable the shader or alter its quality profile.
	 */
	public static function applyPercentage(strength:Float):Float
	{
		return strength * (percentage / 100);
	}

	static function clamp(value:Float, min:Float, max:Float):Float
	{
		return Math.max(min, Math.min(max, value));
	}

	static function clampQuality(value:ShaderQuality):ShaderQuality
	{
		var raw:Int = cast value;
		if (raw < cast ShaderQuality.MINIMUM)
			return ShaderQuality.MINIMUM;
		if (raw > cast ShaderQuality.ULTRA)
			return ShaderQuality.ULTRA;
		return cast raw;
	}
}
