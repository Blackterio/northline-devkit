[Icon( "speed" ), Title( "#nlw.ui.4bef71784d62" ), ClassName( "nlw_power" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWPowerTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.b374c7d179f6" ), Range( 25, 250 ), Step( 1 )]
	public float PowerPercent { get; set; } = 100f;

	public override string Description => NLWText.Get("nlw.ui.96830de42462");
	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.EngineTorqueScale * 100f, 0f, 0f, 0f );
	private Vector4 SelectedSetting
	{
		get => new Vector4( PowerPercent, 0f, 0f, 0f );
		set => PowerPercent = value.x;
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> car.SetTorqueScale( reset ? 1f : setting.x / 100f );
}


[Icon( "tire_repair" ), Title( "#nlw.ui.2dff8c725d99" ), ClassName( "nlw_grip" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWGripTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.bb8dbda31bb4" ), Range( 25, 200 ), Step( 1 )]
	public float GripPercent { get; set; } = 100f;

	public override string Description => NLWText.Get("nlw.ui.d6e807a861f0");
	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.TireGripScale * 100f, 0f, 0f, 0f );
	private Vector4 SelectedSetting
	{
		get => new Vector4( GripPercent, 0f, 0f, 0f );
		set => GripPercent = value.x;
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> car.SetTireGripScale( reset ? 1f : setting.x / 100f );
}


[Icon( "palette" ), Title( "#nlw.ui.f234bf4fbc0a" ), ClassName( "nlw_paint" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWPaintTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.f234bf4fbc0a" )]
	public Color PaintColor { get; set; } = Color.White;

	public override string Description => NLWText.Get("nlw.ui.891ac1f82853");
	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.GetComponent<NLWAppearance>().BodyPaint.r, car.GetComponent<NLWAppearance>().BodyPaint.g, car.GetComponent<NLWAppearance>().BodyPaint.b, 1f );
	private Vector4 SelectedSetting
	{
		get => new Vector4( PaintColor.r, PaintColor.g, PaintColor.b, 1f );
		set => PaintColor = new Color( value.x, value.y, value.z );
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> car.SetBodyPaint( reset ? car.GetComponent<NLWAppearance>().FactoryPaint : new Color( setting.x, setting.y, setting.z ) );
}


[Icon( "settings_input_component" ), Title( "#nlw.ui.915e0772c108" ), ClassName( "nlw_drive" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWDriveTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.167d40861c3b" )]
	public NLWDriveMode Mode { get; set; }

	[Property, Title( "#nlw.ui.6d2ea050a740" )]
	public bool LockRearDifferential { get; set; }

	public override string Description => NLWText.Get("nlw.ui.31ba345dd0f2");
	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( (int)car.DriveOverride, car.RearDifferentialLocked ? 1f : 0f, 0f, 0f );
	private Vector4 SelectedSetting
	{
		get => new Vector4( (int)Mode, LockRearDifferential ? 1f : 0f, 0f, 0f );
		set
		{
			Mode = (NLWDriveMode)value.x;
			LockRearDifferential = value.y > 0.5f;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> reset ? car.SetDriveMode( NLWDriveMode.Factory, false )
			: float.IsFinite( setting.x ) && float.IsFinite( setting.y ) && car.SetDriveMode( (NLWDriveMode)setting.x, setting.y > 0.5f );
}


[Icon( "rotate_right" ), Title( "#nlw.ui.d5cdc19c279b" ), ClassName( "nlw_steering" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWSteeringTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.0695cd9b5c91" ), Range( 25, 300 ), Step( 1 )]
	public float ResponsePercent { get; set; } = 100f;

	[Property, Title( "#nlw.ui.f0ba8fab0a7a" ), Range( 0, 30 ), Step( 0.5f )]
	public float ExtraLock { get; set; }

	[Property, Title( "#nlw.ui.a0dcadfefe38" ), Range( -15, 10 ), Step( 0.5f )]
	public float Camber { get; set; }

	public override string Description => NLWText.Get("nlw.ui.34e5edf54bee");
	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.SteeringResponseScale * 100f, car.ExtraSteeringLock, car.FrontCamber, 0f );
	private Vector4 SelectedSetting
	{
		get => new Vector4( ResponsePercent, ExtraLock, Camber, 0f );
		set
		{
			ResponsePercent = value.x;
			ExtraLock = value.y;
			Camber = value.z;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> reset ? car.SetSteeringGeometry( 1f, 0f, 0f ) : car.SetSteeringGeometry( setting.x / 100f, setting.y, setting.z );
}


[Icon( "tire_repair" ), Title( "#nlw.ui.cc59157a36ae" ), ClassName( "nlw_wheels" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWWheelSizeTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	private const float CentimetersPerInch = 2.54f;

	[Property, Title( "#nlw.ui.df572fc8020f" ), Range( 75, 125 ), Step( 1 )]
	public float FrontRadius { get; set; } = 100f;

	[Property, Title( "#nlw.ui.79abbab9dd25" ), Range( 75, 150 ), Step( 1 )]
	public float RearRadius { get; set; } = 100f;

	[Property, Title( "#nlw.ui.4e5e5093a954" ), Range( 0, 20 ), Step( 0.5f )]
	public float FrontSpacer { get; set; }

	[Property, Title( "#nlw.ui.e1735b6a76e7" ), Range( 0, 20 ), Step( 0.5f )]
	public float RearSpacer { get; set; }

	public override string Description => NLWText.Get("nlw.ui.b7195b81e674");
	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.WheelRadiusScales.x * 100f, car.WheelRadiusScales.y * 100f,
		car.WheelSpacers.x * CentimetersPerInch, car.WheelSpacers.y * CentimetersPerInch );
	private Vector4 SelectedSetting
	{
		get => new Vector4( FrontRadius, RearRadius, FrontSpacer, RearSpacer );
		set
		{
			FrontRadius = value.x;
			RearRadius = value.y;
			FrontSpacer = value.z;
			RearSpacer = value.w;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> reset ? car.SetWheelGeometry( Vector2.One, Vector2.Zero )
			: car.SetWheelGeometry( new Vector2( setting.x, setting.y ) / 100f, new Vector2( setting.z, setting.w ) / CentimetersPerInch );
}

[Icon( "opacity" ), Title( "#nlw.ui.25f0a46e78b5" ), ClassName( "nlw_window_tint" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWWindowTintTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.8f06595993ae" )]
	public Color TintColor { get; set; } = Color.Black;

	[Property, Title( "#nlw.ui.cf436d09f244" ), Range( 0, 100 ), Step( 1 )]
	public float StrengthPercent { get; set; } = 50f;

	public override string Description => NLWText.Get("nlw.ui.aa0a203ee265");
	private Vector4 ReadSetting( NLWDrive car ) => car.WindowTint;
	private Vector4 SelectedSetting
	{
		get => new Vector4( TintColor.r, TintColor.g, TintColor.b, StrengthPercent / 100f );
		set
		{
			TintColor = new Color( value.x, value.y, value.z );
			StrengthPercent = MathF.Round( value.w * 100f );
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> car.SetWindowTint( reset ? Vector4.Zero : setting );
}


[Icon( "light_mode" ), Title( "#nlw.ui.6c767fcd96fb" ), ClassName( "nlw_neon" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWNeonTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.06984c12fe41" )]
	public Color Color { get; set; } = new Color( 0.12f, 0.63f, 1f );

	[Property, Title( "#nlw.ui.3f53fb873461" )]
	public NLWNeonMode Mode { get => _mode; set => _mode=value; }
	private NLWNeonMode _mode=NLWNeonMode.Steady;

	public override string Description => NLWText.Get("nlw.ui.e10af4c2da1e");

	private Vector4 ReadSetting( NLWDrive car )
		=> new Vector4( car.GetComponent<NLWAppearance>().NeonColor.r, car.GetComponent<NLWAppearance>().NeonColor.g, car.GetComponent<NLWAppearance>().NeonColor.b, (int)car.Service.NeonMode );

	private Vector4 SelectedSetting
	{
		get => new Vector4( Color.r, Color.g, Color.b, (int)Mode );
		set
		{
			Color = new Color( value.x, value.y, value.z );
			Mode = (NLWNeonMode)value.w;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> reset ? car.Service.SetNeonKit( 0, car.GetComponent<NLWAppearance>().NeonColor )
			: float.IsFinite( setting.w ) && car.Service.SetNeonKit( (int)setting.w, new Color( setting.x, setting.y, setting.z ) );
}


[Icon( "swap_vert" ), Title( "#nlw.ui.b107537f2bb4" ), ClassName( "nlw_hydraulics" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWHydraulicsTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.ac7dee1366ff" ), Range( 5, 27 ), Step( 1 )]
	public float Stroke { get; set; } = 19f;

	[Property, Title( "#nlw.ui.d4d96fae1b0e" ), Range( 12, 90 ), Step( 1 )]
	public float Speed { get; set; } = 42f;

	public override string Description => NLWText.Get("nlw.ui.6ff7a6589faf");

	private Vector4 ReadSetting( NLWDrive car )
		=> new Vector4( car.HydraulicStroke > 0f ? car.HydraulicStroke : 19f, car.HydraulicSpeed, 0f, 0f );

	private Vector4 SelectedSetting
	{
		get => new Vector4( Stroke, Speed, 0f, 0f );
		set
		{
			Stroke = value.x;
			Speed = value.y;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> car.SetHydraulicKit( setting.x, setting.y, reset );
}


[Icon( "tire_repair" ), Title( "#nlw.ui.1f6c88e24704" ), ClassName( "nlw_wheel_models" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWWheelModelTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.b3d5f8c5f46b" )]
	public NLWWheelDesign Front { get; set; }

	[Property, Title( "#nlw.ui.d8bba06badcf" )]
	public NLWWheelDesign Rear { get; set; }

	public override string Description => NLWText.Get("nlw.ui.c0b35eb96f91");

	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.Service.RimChoice(true), car.Service.RimChoice(false), 0f, 0f );

	private Vector4 SelectedSetting
	{
		get => new Vector4( (int)Front, (int)Rear, 0f, 0f );
		set
		{
			Front = (NLWWheelDesign)value.x;
			Rear = (NLWWheelDesign)value.y;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> reset ? car.Service.SetWheelDesigns(0,0)
			: float.IsFinite( setting.x ) && float.IsFinite( setting.y ) && car.Service.SetWheelDesigns((int)setting.x,(int)setting.y);
}

[Icon( "texture" ), Title( "#nlw.ui.250ee13032bd" ), ClassName( "nlw_rust" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWRustTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.f64ef75f54a3" ), Range( 0, 100 ), Step( 1 )]
	public float Corrosion { get; set; } = 56f;

	[Property, Title( "#nlw.ui.3b9e8c942646" ), Range( 0, 100 ), Step( 1 )]
	public float EdgeBias { get; set; } = 80f;

	[Property, Title( "#nlw.ui.93142b42178f" ), Range( 0, 150 ), Step( 1 )]
	public float Occlusion { get; set; } = 100f;

	[Property, Title( "#nlw.ui.7b9c3b419543" ), Range( 1, 99 ), Step( 1 )]
	public int Pattern { get; set; } = 1;

	public override string Description => NLWText.Get("nlw.ui.adab2fa4722b");
	private Vector4 ReadSetting( NLWDrive car ) => car.Service.BodyWeather;
	private Vector4 SelectedSetting
	{
		get => new Vector4( Corrosion / 100f, EdgeBias / 100f, Occlusion / 100f, Pattern );
		set
		{
			Corrosion = value.x * 100f;
			EdgeBias = value.y * 100f;
			Occlusion = value.z * 100f;
			Pattern = (int)value.w;
		}
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> car.Service.SetBodyWeather( reset ? new Vector4(0f,0.8f,1f,1f) : setting );
}

[Icon( "speed" ), Title( "#nlw.ui.127449d3c910" ), ClassName( "nlw_nitro" ), Group( "#nlw.ui.7ad41a4bfd3c" )]
public sealed class NLWNitroTool : ToolMode
{
	public override string PrimaryAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.f23d150808d3");
	public override string SecondaryAction => NLWText.Get("nlw.ui.9ef160ed666f");
	public override string ReloadAction => NLWText.Get("nlw.ui.75245cbe5a5d")+NLWText.Get("nlw.ui.1d4811e3f7b2");

	public override void OnControl()
	{
		if ( IsProxy ) return;
		if ( Input.Pressed( "attack1" ) ) Edit( ToolInput.Primary );
		if ( Input.Pressed( "attack2" ) ) Edit( ToolInput.Secondary );
		if ( Input.Pressed( "reload" ) ) Edit( ToolInput.Reload );
	}

	private void Edit( ToolInput input )
	{
		var target = TraceSelect();
		var car = target.IsValid() && !target.IsWorld && !target.IsPlayer
			? target.GameObject.GetComponent<NLWDrive>() ?? target.GameObject.GetComponentInParent<NLWDrive>() : null;
		IsValidState = car.IsValid() && car.Service.IsValid() && (input==ToolInput.Secondary || car.Service.WorkshopReady);
		if ( !IsValidState ) return;

		if ( input == ToolInput.Secondary )
			SelectedSetting = ReadSetting( car );
		else
			SetVehicleSetting( car.GameObject, SelectedSetting, input );

		ShootEffects( target );
	}

	[Rpc.Host( NetFlags.OwnerOnly )]
	public void SetVehicleSetting( GameObject target, Vector4 setting, ToolInput input )
	{
		if ( !target.IsValid() || (input!=ToolInput.Primary && input!=ToolInput.Reload) || !float.IsFinite(setting.LengthSquared) ) return;
		var car = target.GetComponent<NLWDrive>();
		if ( !car.IsValid() || !car.Service.IsValid() || car.IsProxy || !CanTarget( car.GameObject ) ) return;
		if ( !car.Service.WorkshopReady || !FireToolAction( input, true ) ) return;
		if ( ApplySetting( car, setting, input == ToolInput.Reload ) )
			FirePostToolAction( input );
	}
	
	[Property, Title( "#nlw.ui.3af19a4fdc76" )]
	public bool Install { get; set; } = true;

	public override string Description => NLWText.Get("nlw.ui.c6da60448316");

	private Vector4 ReadSetting( NLWDrive car ) => new Vector4( car.NitroInstalled ? 1f : 0f, 0f, 0f, 0f );

	private Vector4 SelectedSetting
	{
		get => new Vector4( Install ? 1f : 0f, 0f, 0f, 0f );
		set => Install = value.x == 1f;
	}

	private bool ApplySetting( NLWDrive car, Vector4 setting, bool reset )
		=> reset ? car.SetNitroKit( false ) : (setting.x==0f || setting.x==1f) && car.SetNitroKit( setting.x == 1f );
}
