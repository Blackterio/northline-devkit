/// <summary>
/// Glow sprites for vehicle lamps. Every sprite has its own position, direction, size, color and intensity, and follows
/// the lamps of NLWLamps. Points are local to this object, so a copy on a hinged panel moves with the panel.
/// </summary>
[Title( "Northline Light Sprites" ), Category( "Vehicles" ), Icon( "flare" )]
public sealed class NLWLightSprites : Component
{
	/// <summary>Empty finds the vehicle's own NLWLamps.</summary>
	[Property] public NLWLamps Lamps { get; set; }
	/// <summary>One sprite per entry. The other lists pair with it by index and can be shorter or empty.</summary>
	[Property] public Vector3[] Points { get; set; }
	/// <summary>0 headlight in both modes, 1 low beam only, 2 high beam only, 3 running, 4 brake, 5 reverse, 6 left signal, 7 right signal, 8 running with high beam only.</summary>
	[Property] public int[] Kinds { get; set; }
	/// <summary>1 left, 2 right. The sprite blinks with that signal while it is on, for brake or running lamps that double as signals.</summary>
	[Property] public int[] SignalSides { get; set; }
	/// <summary>Where the lamp shines. Zero uses forward for headlights, backward for running, brake and reverse lamps, and the nearer end for signals.</summary>
	[Property] public Vector3[] Directions { get; set; }
	/// <summary>Width in units. Zero uses 30.</summary>
	[Property] public float[] Sizes { get; set; }
	/// <summary>Zero alpha uses the lamp color, including the one picked in the workshop.</summary>
	[Property] public Color[] Tints { get; set; }
	/// <summary>Intensity, 1 by default.</summary>
	[Property] public float[] Levels { get; set; }
	/// <summary>"bodygroup=choice" shows the sprite with that choice only. Empty always shows it.</summary>
	[Property] public string[] Groups { get; set; }

	private const float Margin = 150f;
	private int _manual = -1;
	private int _lit;
	private bool _shown;
	private int _damage;
	private Color _front;
	private Color _rear;
	private bool _stale = true;
	private bool _unread = true;
	private string[] _names;
	private int[] _picks;
	private string _choices;
	private int _count;
	private float _reach;
	private float _nextState;
	private float _nextLook;
	private Vector3 _boundsAt;
	private SceneDynamicObject _mesh;

	/// <summary>
	/// Lights the sprites from another script instead of NLWLamps, on this client only. One bit per kind: 1 &lt;&lt; 4 is the brake.
	/// A sprite with a signal side also lights with that signal. -1 returns to NLWLamps.
	/// </summary>
	public void SetState( int kinds )
	{
		if ( _manual == kinds ) return;
		_manual = kinds;
		_nextState = 0f;
	}

	/// <summary>Call it after changing the lists at runtime.</summary>
	public void Refresh()
	{
		_stale = _unread = true;
		_nextState = 0f;
	}

	protected override void OnEnabled()
	{
		if ( !Lamps.IsValid() ) Lamps = GetComponentInParent<NLWLamps>( true );
		Refresh();
	}

	protected override void OnDisabled()
	{
		if ( _mesh.IsValid() ) _mesh.Delete();
		_mesh = null;
		_shown = false;
		_lit = 0;
	}

	private int LitKinds()
	{
		if ( _manual >= 0 )
			return Channels( _manual, (_manual & 64) != 0, (_manual & 128) != 0, true );
		if ( !Lamps.IsValid() || !Lamps.Active || !Lamps.Car.IsValid() ) return 0;
		var car = Lamps.Car;
		int mode = Lamps.Mode;
		int lit = mode == 0 ? 0 : mode == 2 ? 269 : 11;
		if ( car.BrakeAmount > .15f || car.HandbrakeEngaged ) lit |= 16;
		if ( car.Gear == -1 ) lit |= 32;
		int signals = Lamps.Signals;
		bool left = signals == 1 || signals == 3;
		bool right = signals == 2 || signals == 3;
		bool blink = Lamps.BlinkOn;
		if ( left && blink ) lit |= 64;
		if ( right && blink ) lit |= 128;
		return Channels( lit, left, right, blink );
	}

	// Three groups of nine bits: sprites without a signal side, with the left one and with the right one.
	private static int Channels( int lit, bool left, bool right, bool blink )
	{
		int blinking = blink ? 511 : 0;
		return lit | (left ? blinking : lit) << 9 | (right ? blinking : lit) << 18;
	}

	protected override void OnPreRender()
	{
		var now = RealTime.Now;
		if ( now >= _nextState )
		{
			_nextState = now + .03f;
			Follow( LitKinds(), now );
		}
		if ( _shown ) _mesh.Transform = WorldTransform;
	}

	private void Follow( int lit, float now )
	{
		if ( lit == 0 )
		{
			if ( _shown ) Hide();
			return;
		}
		if ( now >= _nextLook && Lamps.IsValid() )
		{
			_nextLook = now + .2f;
			if ( _damage != Lamps.DamageState || _front != Lamps.BeamTint || _rear != Lamps.RearTint ||
				(_names != null && _choices != Choices()) ) _stale = true;
		}
		bool built = _stale;
		if ( built ) Build();
		if ( _count == 0 )
		{
			if ( _shown ) Hide();
			return;
		}
		// The bounds have a margin, so they only follow the vehicle every few meters.
		var pose = WorldTransform;
		if ( built || !_shown || pose.Position.DistanceSquared( _boundsAt ) > Margin * Margin ) PlaceBounds( pose );
		if ( _lit != lit || built ) _mesh.Attributes.Set( "NLWLitKinds", lit );
		_lit = lit;
		if ( _shown ) return;
		_mesh.RenderingEnabled = true;
		_shown = true;
	}

	private void Hide()
	{
		if ( _mesh.IsValid() ) _mesh.RenderingEnabled = false;
		_shown = false;
		_lit = 0;
	}

	private void PlaceBounds( Transform pose )
	{
		_boundsAt = pose.Position;
		var scale = MathF.Max( MathF.Abs( pose.Scale.x ), MathF.Max( MathF.Abs( pose.Scale.y ), MathF.Abs( pose.Scale.z ) ) );
		var reach = Vector3.One * (_reach * scale + Margin);
		_mesh.Bounds = new BBox( _boundsAt - reach, _boundsAt + reach );
	}

	// Reads every "bodygroup=choice" once. A rule for a bodygroup the chassis lacks is dropped, so its sprite always shows.
	private void ReadGroups()
	{
		_names = null;
		if ( Groups == null || !Lamps.IsValid() || !Lamps.Chassis.IsValid() ) return;
		var names = new string[Groups.Length];
		var picks = new int[Groups.Length];
		for ( int i = 0; i < Groups.Length; i++ )
		{
			var rule = Groups[i];
			if ( string.IsNullOrEmpty( rule ) ) continue;
			int split = rule.LastIndexOf( '=' );
			int pick = 0;
			bool valid = split > 0 && int.TryParse( rule.Substring( split + 1 ), out pick );
			if ( valid )
			{
				try { Lamps.Chassis.GetBodyGroup( rule.Substring( 0, split ) ); }
				catch ( Exception ) { valid = false; }
			}
			if ( !valid )
			{
				Log.Warning( $"Northline • light sprite {i} of {GameObject.Root.Name} ignores the bodygroup rule '{rule}'." );
				continue;
			}
			names[i] = rule.Substring( 0, split );
			picks[i] = pick;
			_names = names;
			_picks = picks;
		}
	}

	private bool Chosen( int at )
	{
		return _names == null || at >= _names.Length || _names[at] == null ||
			!Lamps.IsValid() || !Lamps.Chassis.IsValid() || Lamps.Chassis.GetBodyGroup( _names[at] ) == _picks[at];
	}

	private string Choices()
	{
		var shown = "";
		for ( int i = 0; i < _names.Length; i++ ) shown += Chosen( i ) ? "1" : "0";
		return shown;
	}

	private static float Linear( float value ) => value <= .04045f ? value / 12.92f : MathF.Pow( (value + .055f) / 1.055f, 2.4f );

	private Color LampColor( int at, int kind )
	{
		if ( Tints != null && at < Tints.Length && Tints[at].a > 0f )
			return new Color( Linear( Tints[at].r ), Linear( Tints[at].g ), Linear( Tints[at].b ) );
		if ( kind <= 2 ) return _front;
		if ( kind <= 4 || kind == 8 ) return _rear;
		return kind == 5 ? new Color( 1f, .95f, .85f ) : new Color( 1f, .42f, .035f );
	}

	private void Build()
	{
		_stale = false;
		_count = 0;
		_damage = Lamps.IsValid() ? Lamps.DamageState : 0;
		_front = Lamps.IsValid() ? Lamps.BeamTint : new Color( 1f, .94f, .84f );
		_rear = Lamps.IsValid() ? Lamps.RearTint : new Color( 1f, .045f, .025f );
		if ( _unread ) ReadGroups();
		_unread = false;
		_choices = _names != null ? Choices() : null;
		if ( Points == null || Points.Length == 0 || Networking.IsDedicatedServer )
			return;
		if ( !_mesh.IsValid() )
		{
			var material = Material.FromShader( "shaders/nlw_light_sprite.shader" );
			if ( !material.IsValid() ) return;
			_mesh = new SceneDynamicObject( Scene.SceneWorld ) { Transform = WorldTransform, Material = material };
			_mesh.Flags.IsOpaque = false;
			_mesh.Flags.IsTranslucent = true;
			_mesh.Flags.CastShadows = false;
		}
		_mesh.Init( Graphics.PrimitiveType.Triangles );
		float reach = 0f;
		for ( int i = 0; i < Points.Length; i++ )
		{
			var point = Points[i];
			int kind = Kinds != null && i < Kinds.Length ? Math.Clamp( Kinds[i], 0, 8 ) : 0;
			int side = SignalSides != null && i < SignalSides.Length ? Math.Clamp( SignalSides[i], 0, 2 ) : 0;
			float size = Sizes != null && i < Sizes.Length && Sizes[i] > 0f ? Sizes[i] : 30f;
			float level = Levels != null && i < Levels.Length ? Levels[i] : 1f;
			if ( level <= 0f || !Chosen( i ) ) continue;
			if ( _damage != 0 && Lamps.IsLampBroken( WorldTransform.PointToWorld( point ) ) ) continue;
			var axis = Directions != null && i < Directions.Length ? Directions[i] : Vector3.Zero;
			if ( axis.IsNearZeroLength ) axis = kind <= 2 || ((kind == 6 || kind == 7) && point.x > 0f) ? Vector3.Forward : Vector3.Backward;
			axis = axis.Normal;
			var color = LampColor( i, kind );
			var light = new Vector4( color.r * level, color.g * level, color.b * level, 0f );
			var a = Corner( point, axis, new Vector4( -1f, -1f, size * .5f, kind + side * 9 ), light );
			var b = Corner( point, axis, new Vector4( 1f, -1f, size * .5f, kind + side * 9 ), light );
			var c = Corner( point, axis, new Vector4( -1f, 1f, size * .5f, kind + side * 9 ), light );
			var d = Corner( point, axis, new Vector4( 1f, 1f, size * .5f, kind + side * 9 ), light );
			_mesh.AddVertex( a );
			_mesh.AddVertex( b );
			_mesh.AddVertex( c );
			_mesh.AddVertex( c );
			_mesh.AddVertex( b );
			_mesh.AddVertex( d );
			reach = MathF.Max( reach, point.Length + size );
			_count++;
		}
		_reach = reach;
	}

	private static Vertex Corner( Vector3 point, Vector3 axis, Vector4 shape, Vector4 light )
	{
		return new Vertex { Position = point, Normal = axis, TexCoord0 = shape, TexCoord1 = light };
	}
}
