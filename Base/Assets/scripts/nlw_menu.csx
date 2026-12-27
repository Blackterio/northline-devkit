using Sandbox.UI;

public sealed class NLWLocalView : Component, Local.IPlayerEvents, Global.IPlayerEvents
{
    private NorthlineService _owner;
    private Sandbox.HudLayer _hud;
    private float _nextHud;
    private static float Amount( Player player, string action )
    {
        if ( player.ActionAmounts.TryGetValue( action, out var value ) )
            return float.IsFinite( value ) ? Math.Clamp( value, 0f, 1f ) : 0f;
        return Input.Down( action, false ) ? 1f : 0f;
    }

    protected override void OnUpdate()
    {
        if ( !_owner.IsValid() ) return;
        if ( !_hud.IsValid() && Time.Now >= _nextHud )
        {
            _hud = Scene.GetAllComponents<Sandbox.HudLayer>().FirstOrDefault();
            _nextHud = Time.Now + 1f;
        }
        _owner.SetInstrumentStyle( Hud.IsVisible( (HudElement)(1 << 15) ),
            _hud.IsValid() ? _hud.CurrentTint : Sandbox.HudLayer.DefaultTint,
            _hud.IsValid() ? new Vector4(_hud.DigitGain,_hud.ScanlinePeriod,_hud.ScanlineThickness,_hud.ScanlineIntensity)
                : new Vector4(1.68f,3.7f,0.55f,0.46f) );
        if ( !Input.UsingController ) return;
        var player = Player.FindLocalPlayer();
        var drive = _owner.GetComponent<NLWDrive>();
        if ( !player.IsValid() || !drive.IsValid() || !drive.DriverSeat.IsValid() ||
            drive.DriverSeat.GetOccupant()!=player.GetComponent<PlayerController>() ) return;
        drive.ReadGamepad( new Vector3( Amount(player,drive.ForwardAction), Amount(player,drive.ReverseAction),
            Amount(player,drive.LeftAction)-Amount(player,drive.RightAction) ) );
    }
    public void OnPlayerFlashlight( PlayerFlashlightEvent e )
    {
        if ( !e.Player.IsValid() ) return;
        var seat=e.Player.GetComponentInParent<NLWSeat>();
        if ( !seat.IsValid() ) return;
        var drive=seat.GetComponentInParent<NLWDrive>();
        if ( drive.IsValid() && drive.DriverSeat==seat ) e.Cancelled=true;
    }
    public void OnCameraPostSetup( CameraComponent camera )
    {
        if ( camera!=Scene.Camera ) return;
        if ( !_owner.IsValid() )
        {
            var screen=GetComponent<ScreenPanel>();
            if(!screen.IsValid())return;
            var panel=screen.GetPanel().Children.OfType<NorthlineShopSurface>().FirstOrDefault();
            if(panel==null)return;
            _owner=panel.Garage;
        }
        if(_owner.IsValid())_owner.ComposeView(camera);
    }
}

[Hide]
public sealed class NLWSpawnRules : Component, Global.ISpawnEvents
{
    public static void Install()
    {
        if(!Networking.IsHost || !Game.IsPlaying)return;
        var scene=Game.ActiveScene;
        if(!scene.IsValid() || scene.GetAllComponents<NLWSpawnRules>().Any())return;
        var obj=scene.CreateObject(false);
        obj.Name="Northline spawn rules";
        obj.Flags|=GameObjectFlags.NotNetworked|GameObjectFlags.NotSaved;
        obj.Components.Create<NLWSpawnRules>();
        obj.Enabled=true;
    }
    public void OnSpawn(Global.ISpawnEvents.SpawnData e)
    {
        if(e.Cancelled || !Networking.IsHost || e.Spawner is not EntitySpawner entity)return;
        if(entity.Entity?.ResourcePath!="registrations/nlw/nlw_aggressor_mk3.sent" &&
           entity.Path!="vehicles/nlw/nlw_aggressor_mk3.prefab")return;
        if(!NLWPreferences.AggressorDenied(e.Player))return;
        e.Cancelled=true;
        if(e.Player!=null)Notices.SendLocalizedNotice(e.Player,"block",Color.Red,"#nlw.ui.8e03ccf1f7c0",null,3f);
    }
}

internal sealed class NLWMenuList
{
    public string Id;
    public string Title;
    public string Icon;
    public Texture Image;
    public Func<ScriptedEntity, bool> Filter;
    private bool _failed;

    public Panel BuildPanel() => new Sandbox.EntityListLocal
    {
        Category = "Vehicle/Northline Workshop", Where = Accepts
    };

    private bool Accepts( ScriptedEntity e )
    {
        if ( _failed || !SpawnMenuCategory.Matches( e.Category, "Vehicle/Northline Workshop", true )
            || SpawnMenuCategory.Matches( e.Category, "Vehicle/Northline Workshop/Service", true ) ) return false;
        try { return Filter( e ); }
        catch ( Exception ex )
        {
            _failed = true;
            Log.Warning( $"Northline list '{Id}': filter failed. {ex.Message}" );
            return false;
        }
    }
}

public static class NLWMenu
{
    private static readonly List<NLWMenuList> Entries = new();
    private static readonly int[] Changes = new int[1];
    internal static int Revision() => Changes[0];

    public static void AddList( string id, string title, Func<ScriptedEntity, bool> filter,
        string icon = "directions_car", Texture image = null )
    {
        if ( string.IsNullOrWhiteSpace( id ) || string.IsNullOrWhiteSpace( title ) || filter == null )
        {
            Log.Warning( "Northline lists require an id, a title and a filter." );
            return;
        }
        var list = new NLWMenuList { Id = id, Title = title, Filter = filter, Icon = icon, Image = image };
        var index = Entries.FindIndex( x => x.Id == id );
        if ( index < 0 ) Entries.Add( list );
        else Entries[index] = list;
        Changes[0]++;
    }

    internal static void AddOptions( NLWVehiclePage page )
    {
        foreach ( var list in Entries )
        {
            var option = page.AddOption( list.Icon, list.Title, list.BuildPanel );
            option.Key = "list:" + list.Id;
            option.IconTexture = list.Image;
        }
    }
}

[Title( "Northline" ), Order( 2110 ), Icon( "directions_car" )]
public sealed class NLWVehiclePage : Sandbox.BaseSpawnMenu
{
    private NLWRevision _menuRevision;
    private int _listRevision;
    public override void Tick()
    {
        if ( IsVisible && (_menuRevision != NLWRevision.Current() || _listRevision != NLWMenu.Revision()) )
            RebuildOptions();
        base.Tick();
    }

    protected override void Rebuild()
    {
        _menuRevision=NLWRevision.Current();
        _listRevision = NLWMenu.Revision();
        AddOption( "apps", NLWText.Get("nlw.ui.449d32ac5ced"), BuildGroup0 );
        AddOption( "directions_car", NLWText.Get("nlw.ui.35a09fc3a340"), BuildGroup1 );
        AddOption( "local_police", NLWText.Get("nlw.ui.c2a0e570f67d"), BuildGroup2 );
        AddOption( "local_gas_station", NLWText.Get("nlw.ui.095f8a67b557"), BuildGroup3 );
        AddOption( "directions_car", "Dukes", BuildGroup4 );
        AddOption( "directions_car", NLWText.Get("nlw.ui.6c6998a2c665"), BuildGroup5 );
        AddOption( "directions_car", NLWText.Get("nlw.ui.ec135cc50425"), BuildGroup6 );
        AddOption( "sports_motorsports", NLWText.Get("nlw.ui.3f3fdb3d7141"), BuildGroup7 );
        AddOption( "sports_motorsports", NLWText.Get("nlw.ui.3abb04877a40"), BuildGroup8 );
        AddOption( "directions_car", NLWText.Get("nlw.ui.56d22418ce8a"), BuildGroup9 );
        AddOption( "directions_car", NLWText.Get("nlw.ui.4554631dfefd"), BuildGroup10 );
        AddOption( "terrain", NLWText.Get("nlw.ui.518530b06d42"), BuildGroup11 );
        AddOption( "terrain", NLWText.Get("nlw.ui.ebb8cfb64f2d"), BuildGroup12 );
        AddOption( "local_shipping", NLWText.Get("nlw.ui.d9e2bd334902"), BuildGroup13 );
        AddOption( "airport_shuttle", NLWText.Get("nlw.ui.c1b3a1f428f3"), BuildGroup14 );
        AddOption( "airport_shuttle", NLWText.Get("nlw.ui.f16a9ea2a7fd"), BuildGroup15 );
        AddOption( "local_shipping", NLWText.Get("nlw.ui.6d09e0de68f1"), BuildGroup16 );
        AddOption( "flight", NLWText.Get("nlw.ui.46a02fbf03d4"), BuildGroup17 );
        AddOption( "helicopter", NLWText.Get("nlw.ui.43de40ee4b96"), BuildGroup18 );
        AddOption( "two_wheeler", NLWText.Get("nlw.ui.9876b8fdea24"), BuildGroup19 );
        AddOption( "terrain", NLWText.Get("nlw.ui.afc7cbb80ba0"), BuildGroup20 );
        AddOption( "local_shipping", NLWText.Get("nlw.ui.fd1ba6cd87e8"), BuildGroup21 );
        AddOption( "waves", NLWText.Get("nlw.ui.96ef91a8f312"), BuildGroup22 );
        AddOption( "rv_hookup", NLWText.Get("nlw.ui.0ed9082ecb17"), BuildGroup23 );
        AddOption( "air", NLWText.Get("nlw.ui.5e9b935349ec"), BuildGroup24 );
        NLWMenu.AddOptions( this );
        AddOption( "settings", NLWText.Get("nlw.ui.985b5e0f2ccf"), BuildGroup25 );
    }

    private bool FilterGroup0( ScriptedEntity e ) => e.Category != "Vehicle/Northline Workshop/Service";
    private Panel BuildGroup0() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop", Where = FilterGroup0 };
    private bool FilterGroup1( ScriptedEntity e ) => e.Category != "Vehicle/Northline Workshop/Service" && !ServiceVehicle( e.ResourcePath ) && !(e.ResourcePath == "registrations/nlw/nlw_f_20.sent" || e.ResourcePath == "registrations/nlw/nlw_t_42.sent" || e.ResourcePath == "registrations/nlw/nlw_a_15.sent" || e.ResourcePath == "registrations/nlw/nlw_h_12.sent" || e.ResourcePath == "registrations/nlw/nlw_h_18.sent" || e.ResourcePath == "registrations/nlw/nlw_h_2.sent" || e.ResourcePath == "registrations/nlw/nlw_h_25.sent" || e.ResourcePath == "registrations/nlw/nlw_h_33.sent" || e.ResourcePath == "registrations/nlw/nlw_h_16.sent" || e.ResourcePath == "registrations/nlw/nlw_aggressor_mk3.sent");
    private Panel BuildGroup1() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop", Where = FilterGroup1 };
    private bool FilterGroup2( ScriptedEntity e ) => ServiceVehicle( e.ResourcePath );
    private Panel BuildGroup2() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop", Where = FilterGroup2 };
    private Panel BuildGroup3() => new NLWServicePage();
    private bool FilterGroup4( ScriptedEntity e ) => e.ResourcePath == "registrations/nlw/dukes.sent" || e.ResourcePath == "registrations/nlw/dukes_jalopy.sent";
    private Panel BuildGroup4() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars", Where = FilterGroup4 };
    private bool FilterGroup5( ScriptedEntity e ) => !(e.ResourcePath == "registrations/nlw/dukes.sent" || e.ResourcePath == "registrations/nlw/dukes_jalopy.sent");
    private Panel BuildGroup5() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Muscle", Where = FilterGroup5 };
    private Panel BuildGroup6() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Sedan" };
    private Panel BuildGroup7() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Sport" };
    private Panel BuildGroup8() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Super" };
    private Panel BuildGroup9() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Compact" };
    private Panel BuildGroup10() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Coupe" };
    private Panel BuildGroup11() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/SUV" };
    private Panel BuildGroup12() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Off-Road" };
    private Panel BuildGroup13() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Pickup" };
    private Panel BuildGroup14() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Van" };
    private Panel BuildGroup15() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Wagon" };
    private Panel BuildGroup16() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Truck" };
    private Panel BuildGroup17() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Planes" };
    private Panel BuildGroup18() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Helicopters" };
    private Panel BuildGroup19() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Bikes" };
    private Panel BuildGroup20() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/ATV" };
    private Panel BuildGroup21() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Cars/Special" };
    private Panel BuildGroup22() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Water" };
    private Panel BuildGroup23() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop/Trailers" };
    private bool FilterGroup24( ScriptedEntity e ) => e.Category == "Vehicle/Northline Workshop/Air" || e.ResourcePath == "registrations/nlw/nlw_deluxo.sent" || e.ResourcePath == "registrations/nlw/nlw_deluxo_time.sent";
    private Panel BuildGroup24() => new Sandbox.EntityListLocal { Category = "Vehicle/Northline Workshop", Where = FilterGroup24 };
    private Panel BuildGroup25() => Options();
    private static bool ServiceVehicle( string path )
    {
        return path == "registrations/nlw/bravado_buffalo_sx.sent" ||
            path == "registrations/nlw/bravado_buffalo_usms.sent" ||
            path == "registrations/nlw/bravado_greenwood_fd.sent" ||
            path == "registrations/nlw/bravado_rumpo_usms.sent" ||
            path == "registrations/nlw/declasse_granger_3600lx_usss.sent" ||
            path == "registrations/nlw/vapid_contender_utility.sent" ||
            path == "registrations/nlw/vapid_scout_sahp.sent" ||
            path == "registrations/nlw/hellenbach_450_ssc_police.sent" ||
            path == "registrations/nlw/vapid_police_cruiser.sent" ||
            path == "registrations/nlw/vapid_police_interceptor.sent" ||
            path == "registrations/nlw/nlw_patrol_m_8.sent" ||
            path == "registrations/nlw/nlw_esperanto_taxi.sent" ||
            path == "registrations/nlw/nlw_rescue_12.sent" ||
            path == "registrations/nlw/nlw_terminal.sent" ||
            path == "registrations/nlw/nlw_riot.sent" ||
            path == "registrations/nlw/nlw_patrol_h_4.sent" ||
            path == "registrations/nlw/nlw_response_h_5.sent";
    }

    private Panel Options()
    {
        var tabs = new TabPanel();
        tabs.AddClass( "nlw-settings-tabs" );
        tabs.StyleSheet.Load( "ui/nlw_spawn.scss" );
        tabs.TabBar.AutoHideText = true;
        tabs.TabBar.MinimumTextWidth = 116;
        var general = SettingsPage( NLWText.Get("nlw.ui.99e7a81de743") );
        general.AddChild<Label>( "nlw-note" ).Text = NLWText.Get("nlw.ui.094af4495e8e");
        general.AddChild<Sandbox.UISheet>().Target=new NLWVehicleSettings();
        tabs.AddTab( NLWText.Get("nlw.ui.d40de76d56d7"), general, "tune" );
        tabs.AddTab( "Keymap", new NLWKeymap(), "keyboard" );

        var camera = SettingsPage( NLWText.Get("nlw.ui.368be2e71eca") );
        camera.AddChild<Sandbox.UISheet>().Target=new NLWCameraSettings();
        tabs.AddTab( NLWText.Get("nlw.ui.ac9b1450af7a"), camera, "videocam" );

        var sound = SettingsPage( NLWText.Get("nlw.ui.8f46f2187417") );
        sound.AddChild<Label>( "nlw-note" ).Text = NLWText.Get("nlw.ui.2807f34f2df9");
        var audio=sound.AddChild<Sandbox.UISheet>();
        audio.Target=new NLWAudioSettings();
        tabs.AddTab( NLWText.Get("nlw.ui.6a40ca96136a"), sound, "volume_up" );

        var hud=new NLWHudMenu();
        tabs.AddTab( "HUD", hud, "speed" );
        hud.Setup();

        if ( Networking.IsHost )
        {
            NLWSpawnRules.Install();
            var host = SettingsPage( NLWText.Get("nlw.ui.93cd1ec35325") );
            host.AddChild<Label>( "nlw-note" ).Text = NLWText.Get("nlw.ui.c3065d658a09");
            var spawn=host.AddChild<Sandbox.UISheet>();
            spawn.AddClass("nlw-spawn-rule");
            spawn.Target=new NLWSpawnSettings();
            host.AddChild<Sandbox.UISheet>().Target=new NLWImpactSettings();
            tabs.AddTab( NLWText.Get("nlw.ui.5a03382f1926"), host, "dns" );
        }
        return tabs;
    }

    private Panel SettingsPage( string title )
    {
        var page = new Panel();
        page.AddClass( "nlw-settings" );
        page.AddChild<Label>( "nlw-heading" ).Text = title;
        return page;
    }

    public NLWVehiclePage()
    {
        CheckExistingTab();
    }

    async System.Threading.Tasks.Task CheckExistingTab()
    {
        System.Threading.Tasks.Task attached = Task.Delay( 1 );
        await attached;
        if ( !IsValid ) return;
        NLWSpawnRules.Install();
        NLWMaterialCache.Begin( Game.ActiveScene );
        foreach ( var parent in AncestorsAndSelf )
        {
            if ( parent is Sandbox.UI.TabPanel tabs )
            {
                var own = tabs.TabBar.Tabs.FirstOrDefault( t => t.UserData == this );
                if ( own == null ) return;
                foreach ( var existing in tabs.TabBar.Tabs.Where( t => t != own && t.Text == "Northline" && t.UserData is Sandbox.BaseSpawnMenu ).ToArray() )
                {
                    if ( existing.Selected ) tabs.TabBar.SelectTab( own );
                    tabs.TabBar.RemoveTab( existing );
                }
                return;
            }
        }
    }
}

/// <summary>
/// The driver's flashlight key works the headlights, also in vehicles without NorthlineService. Added by NLWLamps.
/// </summary>
[Hide]
public sealed class NLWLampKey : Component, Global.IPlayerEvents
{
    public void OnPlayerFlashlight( PlayerFlashlightEvent e )
    {
        if ( !e.Player.IsValid() ) return;
        var lamps=GetComponent<NLWLamps>();
        if ( !lamps.IsValid() || !lamps.Car.IsValid() || !lamps.Car.DriverSeat.IsValid() ) return;
        var driver=lamps.Car.DriverSeat.GetOccupant();
        if ( driver.IsValid() && driver==e.Player.GetComponent<PlayerController>() ) e.Cancelled=true;
    }
}

public sealed class NLWFlightCamera : Component, Local.IPlayerEvents, Global.IPlayerEvents
{
    private NLWDrive _craft;
    private Sandbox.HudLayer _hud;
    private float _nextHud;
    public void OnPlayerFlashlight(PlayerFlashlightEvent e)
    {
        if(!e.Player.IsValid())return;
        var craft=e.Player.GetComponentInParent<NLWDrive>();
        if(craft.IsValid() && craft.Beams!=null && craft.Beams.Length>0)e.Cancelled=true;
    }
    public void OnCameraPostSetup(CameraComponent camera)
    {
        if(camera!=Scene.Camera)return;
        if(!_craft.IsValid())
        {
            var screen=GetComponent<ScreenPanel>();
            if(!screen.IsValid())return;
            var panel=screen.GetPanel().Children.OfType<NLWFlightPanel>().FirstOrDefault();
            if(panel!=null)_craft=panel.Vehicle;
        }
        if(!_craft.IsValid())return;
        if(_craft.CraftCluster)
        {
            if(!_hud.IsValid() && Time.Now>=_nextHud)
            {
                _hud=Scene.GetAllComponents<Sandbox.HudLayer>().FirstOrDefault();
                _nextHud=Time.Now+1f;
            }
            _craft.SetFlightStyle(Hud.IsVisible((HudElement)(1<<15)),
                _hud.IsValid()?_hud.CurrentTint:Sandbox.HudLayer.DefaultTint,
                _hud.IsValid()?new Vector4(_hud.DigitGain,_hud.ScanlinePeriod,_hud.ScanlineThickness,_hud.ScanlineIntensity):
                    new Vector4(1.68f,3.7f,.55f,.46f));
            if(_craft.FlightView || _craft.Kind==NLWVehicleKind.Tank)
            {
                var canvas=_hud.IsValid()?_hud.Canvas:null;
                var vitals=canvas.IsValid()?canvas.Section<Sandbox.VitalsSection>(false):null;
                _craft.SetVitalsEdge(vitals!=null && vitals.BoxTop>0f && canvas.PixelSize.y>0f?
                    vitals.BoxTop/canvas.PixelSize.y:0f);
            }
        }
        _craft.CameraSetup(camera);
    }
}

public sealed class NLWCameraSettings
{
    [Property, Title( "#nlw.ui.7f5a5b9dff2c" ), Group("#nlw.ui.4e8f42cd216f"), Order(0), Range( 0.8f, 1.6f ), Step( 0.05f )]
    public float Distance { get => NLWPreferences.Read( 0 ); set => NLWPreferences.Set( 0, value ); }
    [Property, Title( "#nlw.ui.e2b07a3dc55e" ), Group("#nlw.ui.4e8f42cd216f"), Order(1), Range( -12f, 40f ), Step( 1f )]
    public float Height { get => NLWPreferences.Read( 1 ); set => NLWPreferences.Set( 1, value ); }
    [Property, Title( "#nlw.ui.036a76cb9b4a" ), Group("#nlw.ui.4e8f42cd216f"), Order(2), Range( -12f, 20f ), Step( 1f )]
    public float FieldOfView { get => NLWPreferences.Read( 2 ); set => NLWPreferences.Set( 2, value ); }
    [Property, Title( "#nlw.ui.aad66ca9420f" ), Group("#nlw.ui.dcd772f0ed06"), Order(3), Range( 0f, 1f ), Step( 0.05f )]
    public float Motion { get => NLWPreferences.Read( 3 ); set => NLWPreferences.Set( 3, value ); }
    [Property, Title( "#nlw.ui.778828ee0582" ), Group("#nlw.ui.dcd772f0ed06"), Order(4), Range( 0f, 12f ), Step( 0.5f )]
		[Description( "#nlw.ui.30ac38aa9856" )]
    public float Recenter { get => NLWPreferences.Read( 5 ); set => NLWPreferences.Set( 5, value ); }
    [Property, Title( "#nlw.ui.29e92d6e0820" ), Group("#nlw.ui.dcd772f0ed06"), Order(5)]
		[Description( "#nlw.ui.904f0381b0c8" )]
    public bool DriftMode { get => NLWPreferences.Read( 4 ) > 0f; set => NLWPreferences.Set( 4, value ? 1f : 0f ); }
    [Property, Title( "#nlw.ui.d62722e1e971" ), Group("#nlw.ui.dcd772f0ed06"), Order(6)]
    public bool ReverseView { get => NLWPreferences.Read( 6 ) > 0f; set => NLWPreferences.Set( 6, value ? 1f : 0f ); }
    [Property, Title( "#nlw.ui.313169460234" ), Group("#nlw.ui.04f321a46487"), Order(7), Range( 0f, 1.5f ), Step( 0.05f )]
    public float CockpitEffects { get => NLWPreferences.Read( 7 ); set => NLWPreferences.Set( 7, value ); }
    [Property, Title( "#nlw.ui.44252ca0d945" ), Group("#nlw.ui.04f321a46487"), Order(8), Range( 0f, 1f ), Step( 0.05f )]
    public float CockpitLookAhead { get => NLWPreferences.Read( 8 ); set => NLWPreferences.Set( 8, value ); }
    [Property, Title("#nlw.ui.70795e8db2d0"), Group("#nlw.ui.da90ec86f10c"), Order(9), Range( 0, 100 ), Step( 1 )]
    [Description("#nlw.ui.f27760ee8355")]
    public int SpeedFraming { get => (int)NLWPreferences.Read( 34 ); set => NLWPreferences.Set( 34, value ); }
    [Property, Title("#nlw.ui.da6834d8876a"), Group("#nlw.ui.da90ec86f10c"), Order(10), Range( 0, 100 ), Step( 1 )]
    [Description("#nlw.ui.ace400b838ff")]
    public int SpeedBlur { get => (int)NLWPreferences.Read( 35 ); set => NLWPreferences.Set( 35, value ); }
    [Property, Title("#nlw.ui.3f884b0450b0"), Group("#nlw.ui.da90ec86f10c"), Order(11), Range( 0, 100 ), Step( 1 )]
    [Description("#nlw.ui.399c966bded0")]
    public int SpeedColor { get => (int)NLWPreferences.Read( 36 ); set => NLWPreferences.Set( 36, value ); }
    [Property, Title("#nlw.ui.12b55b1b1de0"), Group("#nlw.ui.da90ec86f10c"), Order(12), Range( 0, 100 ), Step( 1 )]
    [Description("#nlw.ui.fdb623c2749b")]
    public int SpeedShake { get => (int)NLWPreferences.Read( 37 ); set => NLWPreferences.Set( 37, value ); }
}
public sealed class NLWVehicleSettings
{
    [Property, Title("#nlw.ui.f24368978ed5"), Group("#nlw.ui.517c6d91fcdb"), Order(0)]
    [Description("#nlw.ui.abbb15e04269")]
    public bool ShowHud { get => NLWPreferences.ShowHud(); set => NLWPreferences.Set(32,value?1f:0f); }
    [Property, Title("#nlw.ui.f22b32f171bd"), Group("#nlw.ui.517c6d91fcdb"), Order(1)]
    [Description("#nlw.ui.2184b83c968b")]
    public bool MilesPerHour { get => NLWPreferences.Miles(); set => NLWPreferences.Set(28,value?1f:0f); }
    [Property, Title( "#nlw.ui.b79a75c0c2d2" ), Range( 60, 140 ), Step( 5 ), Group("#nlw.ui.a4bba03c40fd"), Order(2)]
    public int Steering { get => (int)NLWPreferences.Read( 9 ); set => NLWPreferences.Set( 9, value ); }
    [Property, Title( "#nlw.ui.616f45d77989" ), Range( 70, 120 ), Step( 5 ), Group("#nlw.ui.a4bba03c40fd"), Order(3)]
        [Description( "#nlw.ui.9bdf903b7e8a" )]
    public int SpeedLock { get => (int)NLWPreferences.Read( 10 ); set => NLWPreferences.Set( 10, value ); }
    [Property, Title( "#nlw.ui.892efe9f5f8b" ), Range( 0, 100 ), Step( 5 ), Group("#nlw.ui.a4bba03c40fd"), Order(4)]
        [Description( "#nlw.ui.a346a9da3818" )]
    public int Drift { get => (int)NLWPreferences.Read( 12 ); set => NLWPreferences.Set( 12, value ); }
    [Property, Title( "#nlw.ui.c28ce74342fd" ), Range( 50, 150 ), Step( 5 ), Group("#nlw.ui.a4bba03c40fd"), Order(5)]
    public int Throttle { get => (int)NLWPreferences.Read( 11 ); set => NLWPreferences.Set( 11, value ); }
    [Property, Title("#nlw.ui.53dedae27eb8"), Group("#nlw.ui.a4bba03c40fd"), Order(6)]
    [Description("#nlw.ui.4add1e8e25dd")]
    public bool FullWithoutShift { get => NLWPreferences.Read(29)>0f; set => NLWPreferences.Set(29,value?1f:0f); }
    [Property, Title("#nlw.ui.b77c7040f816"), Group("#nlw.ui.89cc0e40297f"), Order(7)]
    [Description("#nlw.ui.5bc40ff8f47e")]
    public bool ShowDirt { get => NLWPreferences.ShowDirt(); set => NLWPreferences.Set(38,value?1f:0f); }
    [Property, Title("#nlw.ui.ce697ed46bc7"), Group("#nlw.ui.89cc0e40297f"), Order(8)]
    [Description("#nlw.ui.b02b6088dda7")]
    public bool PreloadTextures { get => NLWPreferences.PreloadTextures(); set => NLWPreferences.Set(31,value?1f:0f); }
}

public sealed class NLWSpawnSettings
{
    [Property, Title("#nlw.ui.1ec64337ad9b"), Group("#nlw.ui.13c3fc48b976"), Order(0)]
    [Description("#nlw.ui.682e4d13a99d")]
    public bool RestrictAggressor { get => NLWPreferences.Read(30)>0f; set => NLWPreferences.Set(30,value?1f:0f); }
}

public sealed class NLWImpactSettings
{
    [Property, Title("#nlw.ui.be8be3a29f83"), Group("#nlw.ui.15de995258d4"), Order(0)]
    public bool BodyDeformation { get => NLWPreferences.Read(13)>0f; set => NLWPreferences.Set(13,value?1f:0f); }
    [Property, Title("#nlw.ui.dfc0978bd440"), Group("#nlw.ui.15de995258d4"), Order(1)]
    public bool WheelDeformation { get => NLWPreferences.Read(14)>0f; set => NLWPreferences.Set(14,value?1f:0f); }
    [Property, Title("#nlw.ui.9eee1c3d637b"), Group("#nlw.ui.15de995258d4"), Order(2)]
    public bool DentShader { get => NLWPreferences.Read(15)>0f; set => NLWPreferences.Set(15,value?1f:0f); }
}
public sealed class NLWAudioSettings
{
    [Property, Title( "#nlw.ui.80b668698330" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.77e13b86fbed"), Order(0)]
    public int Master { get => (int)NLWPreferences.Read( 17 ); set => NLWPreferences.Set( 17, value ); }
    [Property, Title( "#nlw.ui.a0481eb04214" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1564e28712cf"), Order(1)]
    public int Motor { get => (int)NLWPreferences.Read( 18 ); set => NLWPreferences.Set( 18, value ); }
    [Property, Title( "#nlw.ui.5d584014120f" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1564e28712cf"), Order(2)]
    public int Blower { get => (int)NLWPreferences.Read( 23 ); set => NLWPreferences.Set( 23, value ); }
    [Property, Title( "#nlw.ui.be896dccea93" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1564e28712cf"), Order(3)]
    public int Turbo { get => (int)NLWPreferences.Read( 24 ); set => NLWPreferences.Set( 24, value ); }
    [Property, Title( "#nlw.ui.1f2d8b33b12b" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1564e28712cf"), Order(4)]
    public int Nitro { get => (int)NLWPreferences.Read( 25 ); set => NLWPreferences.Set( 25, value ); }
    [Property, Title( "#nlw.ui.d75211033f0b" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1da456d5733e"), Order(5)]
    public int Rolling { get => (int)NLWPreferences.Read( 19 ); set => NLWPreferences.Set( 19, value ); }
    [Property, Title( "#nlw.ui.2afb2e186873" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1da456d5733e"), Order(6)]
    public int Surface { get => (int)NLWPreferences.Read( 20 ); set => NLWPreferences.Set( 20, value ); }
    [Property, Title( "#nlw.ui.377206e22cf4" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1da456d5733e"), Order(7)]
    public int Skid { get => (int)NLWPreferences.Read( 21 ); set => NLWPreferences.Set( 21, value ); }
    [Property, Title( "#nlw.ui.cec21d034a99" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.1da456d5733e"), Order(8)]
    public int Suspension { get => (int)NLWPreferences.Read( 22 ); set => NLWPreferences.Set( 22, value ); }
    [Property, Title( "#nlw.ui.cb24ea4831d7" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.87df770954ef"), Order(9)]
    public int Signals { get => (int)NLWPreferences.Read( 26 ); set => NLWPreferences.Set( 26, value ); }
    [Property, Title( "#nlw.ui.25dc2971dd07" ), Range( 0, 150 ), Step( 5 ), Group("#nlw.ui.87df770954ef"), Order(10)]
    public int Impact { get => (int)NLWPreferences.Read( 27 ); set => NLWPreferences.Set( 27, value ); }
}

public sealed class NLWHudControls
{
    internal int Category;
    internal NLWHudMenu Page;
    private Color Ink() => NLWHudProfiles.Tint(Category);
    private void Adjust(Color color,float scale)
    {
        NLWHudProfiles.Edit(Category,color,scale);
        Page.Adjusted();
    }

    [Property, Title("#nlw.ui.21b4d916f326"), Range(0,255), Step(1), Order(0)]
    public int Red
    {
        get => (int)MathF.Round(Ink().r*255f);
        set => Adjust(new Color(value/255f,Ink().g,Ink().b),NLWHudProfiles.Scale(Category));
    }
    [Property, Title("#nlw.ui.a4bb19e1436f"), Range(0,255), Step(1), Order(1)]
    public int Green
    {
        get => (int)MathF.Round(Ink().g*255f);
        set => Adjust(new Color(Ink().r,value/255f,Ink().b),NLWHudProfiles.Scale(Category));
    }
    [Property, Title("#nlw.ui.66d12fb99282"), Range(0,255), Step(1), Order(2)]
    public int Blue
    {
        get => (int)MathF.Round(Ink().b*255f);
        set => Adjust(new Color(Ink().r,Ink().g,value/255f),NLWHudProfiles.Scale(Category));
    }
    [Property, Title("#nlw.ui.95ad688607f5"), Range(65,150), Step(1), Order(3)]
    public int Scale
    {
        get => (int)MathF.Round(NLWHudProfiles.Scale(Category)*100f);
        set => Adjust(Ink(),value/100f);
    }
}

public sealed class NLWHudButton : Panel
{
    public NLWHudMenu Page;
    public string Command;
    public int Slot;
    public Label Caption;

    protected override void OnClick(MousePanelEvent e)
    {
        e.StopPropagation();
        if(e.MouseButton==MouseButtons.Left)Page.Choose(Command,Slot);
    }
}

public sealed class NLWHudMenu : Panel
{
    private int _group;
    private Panel[] _groups;
    private Label[] _summaries;
    private Panel[] _dots;
    private Color[] _palette;
    private Panel[] _swatches;
    private Panel[] _modes;
    private Panel _cluster;
    private NLWInstruments _preview;
    private Label _values;
    private Label _disabled;
    private Panel _sample;
    private Sandbox.UISheet _sheet;
    private NLWHudControls _controls;
    private bool _dirty;
    private bool _miles;
    private float _width;

    private Label Line(Panel parent,string css,string title)
    {
        var text=parent.AddChild<Label>();
        text.AddClass(css);
        text.Text=title;
        return text;
    }

    private NLWHudButton Button(Panel parent,string command,int slot,string title)
    {
        var button=parent.AddChild<NLWHudButton>();
        button.AddClass("hm-button");
        button.AddClass("hm-"+command);
        button.Page=this;
        button.Command=command;
        button.Slot=slot;
        if(title!=null)button.Caption=Line(button,"hm-caption",title);
        return button;
    }

    public void Setup()
    {
        AddClass("nlw-hud-menu");
        var categories=new string[]{NLWText.Get("nlw.ui.7bf65e1dd4c5"),NLWText.Get("nlw.ui.5cfa24ab8dd8"),NLWText.Get("nlw.ui.96ef91a8f312"),NLWText.Get("nlw.ui.4d4685c40631")};
        var icons=new string[]{"directions_car","flight","directions_boat","shield"};
        var bar=AddChild<Panel>("hm-bar");
        _groups=new Panel[categories.Length];
        _summaries=new Label[categories.Length];
        _dots=new Panel[categories.Length];
        for(int i=0;i<categories.Length;i++)
        {
            var group=Button(bar,"group",i,null);
            _groups[i]=group;
            group.AddChild<IconPanel>("hm-icon").Text=icons[i];
            var details=group.AddChild<Panel>("hm-details");
            group.Caption=Line(details,"hm-caption",categories[i]);
            var state=details.AddChild<Panel>("hm-state");
            _dots[i]=state.AddChild<Panel>("hm-dot");
            _summaries[i]=Line(state,"hm-summary","");
            Summary(i);
        }

        var body=AddChild<Panel>("hm-body");
        var viewport=body.AddChild<Panel>("hm-viewport");
        var info=viewport.AddChild<Panel>("hm-info");
        Line(info,"hm-heading",NLWText.Get("nlw.ui.2b13c2ebe58f"));
        _sample=info.AddChild<Panel>("hm-sample");
        _values=Line(info,"hm-values","");
        var preview=viewport.AddChild<Panel>("hm-preview");
        _cluster=preview.AddChild<Panel>("hm-stage").AddChild<Panel>("cluster");
        _disabled=Line(viewport,"hm-disabled",NLWText.Get("nlw.ui.d8262400bc94"));

        var edit=body.AddChild<Panel>("hm-edit");
        var modes=edit.AddChild<Panel>("hm-modes");
        _modes=new Panel[3];
        _modes[0]=Button(modes,"mode",0,"Northline");
        _modes[1]=Button(modes,"mode",1,"Tactical");
        _modes[1].Tooltip=NLWText.Get("nlw.ui.ddd0de74ebf2");
        _modes[2]=Button(modes,"mode",2,"Mesa");
        var header=edit.AddChild<Panel>("hm-section");
        Line(header,"hm-title",NLWText.Get("nlw.ui.717f571b7b58"));
        Button(header,"reset",0,NLWText.Get("nlw.ui.407f871778d3"));
        var colors=edit.AddChild<Panel>("hm-palette");
        _palette=new Color[]{
            new Color(1f,1f,1f),new Color(247f/255f,196f/255f,77f/255f),new Color(1f,.41f,.14f),
            new Color(1f,.22f,.33f),new Color(1f,.27f,.73f),new Color(.72f,.42f,1f),
            new Color(.30f,.58f,1f),new Color(.16f,.86f,1f),
            new Color(83f/255f,230f/255f,207f/255f),new Color(96f/255f,1f,144f/255f)
        };
        _swatches=new Panel[_palette.Length];
        for(int i=0;i<_palette.Length;i++)
        {
            var swatch=Button(colors,"swatch",i,null);
            swatch.AddChild<Panel>("hm-chip").Style.BackgroundColor=_palette[i];
            _swatches[i]=swatch;
        }
        _sheet=edit.AddChild<Sandbox.UISheet>();
        _sheet.PropertyFilter=Sandbox.UISheet.PropertiesAndButtons;
        Refresh();
    }

    private void Summary(int group)
    {
        _dots[group].Style.BackgroundColor=NLWHudProfiles.Tint(group);
        _summaries[group].Text=$"{NLWHudProfiles.Scale(group):0%}";
    }

    public override void Tick()
    {
        base.Tick();
        if(!IsVisible || !_cluster.IsValid())return;
        float width=Box.Rect.Width*ScaleFromScreen;
        if(width!=_width)
        {
            _width=width;
            SetClass("compact",width<850f);
            SetClass("stacked",width<700f);
            SetClass("narrow",width<540f);
        }
        _disabled.SetClass("hm-hidden",NLWPreferences.ShowHud());
        if(!_dirty && _miles==NLWPreferences.Miles())return;
        _dirty=false;
        _miles=NLWPreferences.Miles();
        Summary(_group);
        var color=NLWHudProfiles.Tint(_group);
        _sample.Style.BackgroundColor=color;
        int r=_controls.Red,g=_controls.Green,b=_controls.Blue;
        _values.Text=$"{_controls.Scale}%   /   #{r:X2}{g:X2}{b:X2}";
        for(int i=0;i<_palette.Length;i++)
        {
            var swatch=_palette[i];
            _swatches[i].SetClass("selected",MathF.Round(swatch.r*255f)==r &&
                MathF.Round(swatch.g*255f)==g && MathF.Round(swatch.b*255f)==b);
        }
        if(_preview==null)_preview=new NLWInstruments();
        _preview.Preview(_cluster,_group);
    }

    public override void OnDeleted()
    {
        _preview?.Release();
        base.OnDeleted();
    }

    public void Adjusted() => _dirty=true;

    private void Refresh()
    {
        for(int i=0;i<_groups.Length;i++)_groups[i].SetClass("selected",i==_group);
        int mode=NLWHudProfiles.Mode(_group);
        _modes[NLWHudProfiles.Tactical].SetClass("hm-hidden",_group!=2);
        _modes[NLWHudProfiles.Mesa].SetClass("hm-hidden",_group==1);
        ((NLWHudButton)_modes[0]).Caption.Text=_group==1?NLWText.Get("nlw.ui.40db90d72266"):"Northline";
        _modes[0].Tooltip=_group==3?NLWText.Get("nlw.ui.882384bce7c2"):"";
        _modes[2].Tooltip=_modes[0].Tooltip;
        for(int i=0;i<_modes.Length;i++)_modes[i].SetClass("selected",i==mode);

        var height=Length.Pixels(mode==NLWHudProfiles.Tactical?344f:mode==NLWHudProfiles.Mesa?(_group==2?242f:212f):202f);
        var width=Length.Pixels(mode==NLWHudProfiles.Tactical?454f:304f);
        _cluster.Parent.Style.Width=width;
        _cluster.Style.Width=width;
        _cluster.Parent.Style.Height=height;
        _cluster.Style.Height=height;

        _controls=new NLWHudControls();
        _controls.Category=_group;
        _controls.Page=this;
        _sheet.Target=_controls;
        _dirty=true;
    }

    public void Choose(string action,int slot)
    {
        if(action=="group")_group=slot;
        else if(action=="reset")NLWHudProfiles.Reset(_group);
        else if(action=="swatch")NLWHudProfiles.Edit(_group,_palette[slot],NLWHudProfiles.Scale(_group));
        else if(action=="mode")NLWHudProfiles.Choose(_group,slot);
        else return;
        Refresh();
    }
}

public sealed class NLWKeyButton : Panel
{
    public NLWKeymap Page;
    public string Code;
    public int ActionId;
    public Label Badge;
    protected override void OnClick(MousePanelEvent e)
    {
        e.StopPropagation();
        if(e.MouseButton==MouseButtons.Left)Page.Choose(this);
    }
}

public sealed class NLWKeymap : Panel
{
    private Panel _list;
    private Panel _items;
    private Label _title;
    private Label _detail;
    private Label _feedback;
    private Label _acceptText;
    private Panel _accept;
    private Panel _cancel;
    private Panel _restore;
    private Panel _reset;
    private NLWKeyButton[] _rows;
    private string[] _titles;
    private List<NLWKeyButton> _caps;
    private int _selected=-1;
    private int _swap=-1;
    private bool _resetting;
    private int _revision;
    private float _width;
    private bool _positioned;

    private Panel Block(Panel parent,string css)
    {
        var p=parent.AddChild<Panel>();
        p.AddClass(css);
        return p;
    }
    private Label TextLine(Panel parent,string css,string value)
    {
        var label=parent.AddChild<Label>();
        label.AddClass(css);
        label.Text=value;
        return label;
    }
    private NLWKeyButton Button(Panel parent,string css,int id,string code)
    {
        var button=parent.AddChild<NLWKeyButton>();
        button.AddClass(css);
        button.Page=this;
        button.ActionId=id;
        button.Code=code;
        return button;
    }
    private void Heading(string name) => TextLine(_items,"km-group",name);
    private void ActionRow(int id,string name)
    {
        var row=Button(_items,"km-row",id,null);
        _titles[id]=name;
        _rows[id]=row;
        TextLine(row,"km-name",name);
        row.Badge=TextLine(row,"km-badge","");
    }
    private void Cap(Panel part,string code,string text,float x,float y,float width,float height,bool available)
    {
        var key=Button(part,"km-cap",available?-1:-2,code);
        float columns=part.HasClass("km-main")?15f:part.HasClass("km-nav")?3f:4f;
        key.Style.Left=Length.Percent(100f*x/columns);
        key.Style.Top=Length.Percent(100f*y/6.25f);
        key.Style.Width=Length.Percent(100f*width/columns);
        key.Style.Height=Length.Percent(100f*height/6.25f);
        key.SetClass("locked",!available);
        key.SetClass("small",text.Length>2 && width<2f);
        key.Badge=TextLine(key,"km-face",text);
        _caps.Add(key);
    }
    public NLWKeymap()
    {
        AddClass("nlw-keymap");
        StyleSheet.Load("ui/nlw_keymap.scss");
        _rows=new NLWKeyButton[NLWKeys.Count];
        _titles=new string[NLWKeys.Count];
        _caps=new List<NLWKeyButton>();
        var header=Block(this,"km-header");
        TextLine(header,"km-heading","Keymap");
        TextLine(header,"km-legend",NLWText.Get("nlw.ui.a0769f16635b"));
        TextLine(header,"km-legend",NLWText.Get("nlw.ui.9cf249e2a881")).AddClass("current");
        TextLine(header,"km-legend",NLWText.Get("nlw.ui.7ae204baf298")).AddClass("muted");

        var body=Block(this,"km-body");
        _list=Block(body,"km-list");
        _items=Block(_list,"km-items");
        Heading(NLWText.Get("nlw.ui.7ad17a0f2d3b"));
        ActionRow(NLWKeys.Forward,NLWText.Get("nlw.ui.d7ed7d4e0db9"));
        ActionRow(NLWKeys.Reverse,NLWText.Get("nlw.ui.46f6129c26cb"));
        ActionRow(NLWKeys.Left,NLWText.Get("nlw.ui.a0f2c412d4bd"));
        ActionRow(NLWKeys.Right,NLWText.Get("nlw.ui.e10591bae7d3"));
        ActionRow(NLWKeys.Brake,NLWText.Get("nlw.ui.0c67e022f834"));
        ActionRow(NLWKeys.Throttle,NLWText.Get("nlw.ui.5b1b628cd58a"));
        ActionRow(NLWKeys.Boost,NLWText.Get("nlw.ui.5c5212660465"));
        ActionRow(NLWKeys.Lower,NLWText.Get("nlw.ui.0af30eaf5aa3"));
        ActionRow(NLWKeys.Horn,NLWText.Get("nlw.ui.16ab78e90b7d"));
        ActionRow(NLWKeys.View,NLWText.Get("nlw.ui.3c48e1b456be"));
        ActionRow(NLWKeys.OtherView,NLWText.Get("nlw.ui.b6c248a813f6"));
        ActionRow(NLWKeys.Radial,NLWText.Get("nlw.ui.1468132e5fba"));
        ActionRow(NLWKeys.Service,NLWText.Get("nlw.ui.c0ea3c260ca8"));
        Heading(NLWText.Get("nlw.ui.3fbfe7dde554"));
        ActionRow(NLWKeys.Lights,NLWText.Get("nlw.ui.ce7bb9c56423"));
        ActionRow(NLWKeys.Lamp,NLWText.Get("nlw.ui.1661cd7f2a4f"));
        ActionRow(NLWKeys.SignalLeft,NLWText.Get("nlw.ui.763be13a93b8"));
        ActionRow(NLWKeys.SignalRight,NLWText.Get("nlw.ui.b91d0d1c825c"));
        ActionRow(NLWKeys.Hazard,NLWText.Get("nlw.ui.a3d9e78b3009"));
        ActionRow(NLWKeys.Beacon,NLWText.Get("nlw.ui.e504566e4aba"));
        ActionRow(NLWKeys.Siren,NLWText.Get("nlw.ui.ccf3801b4e78"));
        Heading(NLWText.Get("nlw.ui.eedac80daa57"));
        ActionRow(NLWKeys.Gear,NLWText.Get("nlw.ui.254c5b113c50"));
        ActionRow(NLWKeys.PitchDown,NLWText.Get("nlw.ui.33445c80a5f3"));
        ActionRow(NLWKeys.PitchUp,NLWText.Get("nlw.ui.20dbb73937dd"));
        ActionRow(NLWKeys.YawLeft,NLWText.Get("nlw.ui.7c4aed725154"));
        ActionRow(NLWKeys.YawRight,NLWText.Get("nlw.ui.59436cb9d7c4"));
        Heading(NLWText.Get("nlw.ui.72d77f21317c"));
        ActionRow(NLWKeys.Radio,NLWText.Get("nlw.ui.8f9ec4549285"));
        ActionRow(NLWKeys.Station,NLWText.Get("nlw.ui.835b53211580"));
        Heading(NLWText.Get("nlw.ui.9c7c106bac26"));
        ActionRow(NLWKeys.Seat1,NLWText.Get("nlw.ui.22a41acac190"));
        ActionRow(NLWKeys.Seat2,NLWText.Get("nlw.ui.19e7892fecf6"));
        ActionRow(NLWKeys.Seat3,NLWText.Get("nlw.ui.b69660d9055f"));
        ActionRow(NLWKeys.Seat4,NLWText.Get("nlw.ui.92c796a2a30c"));
        ActionRow(NLWKeys.Seat5,NLWText.Get("nlw.ui.85f865360dd4"));
        ActionRow(NLWKeys.Seat6,NLWText.Get("nlw.ui.990289f7f3db"));
        ActionRow(NLWKeys.Seat7,NLWText.Get("nlw.ui.2a2cde1406e1"));
        ActionRow(NLWKeys.Seat8,NLWText.Get("nlw.ui.141fa09646ca"));
        ActionRow(NLWKeys.Seat9,NLWText.Get("nlw.ui.47760218225f"));
        Heading(NLWText.Get("nlw.ui.c3ad92311975"));
        ActionRow(NLWKeys.RaiseAll,NLWText.Get("nlw.ui.7b8816bcd248"));
        ActionRow(NLWKeys.LowerAll,NLWText.Get("nlw.ui.0f4afb94882f"));
        ActionRow(NLWKeys.Center,NLWText.Get("nlw.ui.4a9e44597cd4"));
        ActionRow(NLWKeys.Front,NLWText.Get("nlw.ui.a42329413b41"));
        ActionRow(NLWKeys.Rear,NLWText.Get("nlw.ui.d39ec51347f0"));
        ActionRow(NLWKeys.SideLeft,NLWText.Get("nlw.ui.5634fc856d1b"));
        ActionRow(NLWKeys.SideRight,NLWText.Get("nlw.ui.99dbbb2b43dc"));
        ActionRow(NLWKeys.FrontLeft,NLWText.Get("nlw.ui.ccfac8375b92"));
        ActionRow(NLWKeys.FrontRight,NLWText.Get("nlw.ui.f9b789eaf851"));
        ActionRow(NLWKeys.RearLeft,NLWText.Get("nlw.ui.4e180529ddc3"));
        ActionRow(NLWKeys.RearRight,NLWText.Get("nlw.ui.b97a1216a244"));
        Heading(NLWText.Get("nlw.ui.6c50317db885"));
        ActionRow(NLWKeys.Previous,NLWText.Get("nlw.ui.e4cba18b31ad"));
        ActionRow(NLWKeys.Next,NLWText.Get("nlw.ui.8301d549b399"));
        var workspace=Block(body,"km-workspace");
        var board=Block(workspace,"km-board");
        var main=Block(board,"km-main");
        var nav=Block(board,"km-nav");
        var pad=Block(board,"km-pad");
        Cap(main,"ESCAPE","Esc",0f,0f,1f,1f,false);
        Cap(main,"F1","F1",2f,0f,1f,1f,false);
        Cap(main,"F2","F2",3f,0f,1f,1f,false);
        Cap(main,"F3","F3",4f,0f,1f,1f,false);
        Cap(main,"F4","F4",5f,0f,1f,1f,false);
        Cap(main,"F5","F5",6.5f,0f,1f,1f,false);
        Cap(main,"F6","F6",7.5f,0f,1f,1f,false);
        Cap(main,"F7","F7",8.5f,0f,1f,1f,false);
        Cap(main,"F8","F8",9.5f,0f,1f,1f,false);
        Cap(main,"F9","F9",11f,0f,1f,1f,false);
        Cap(main,"F10","F10",12f,0f,1f,1f,false);
        Cap(main,"F11","F11",13f,0f,1f,1f,false);
        Cap(main,"F12","F12",14f,0f,1f,1f,false);
        Cap(main,"~","~",0f,1.25f,1f,1f,false);
        Cap(main,"1","1",1f,1.25f,1f,1f,true);
        Cap(main,"2","2",2f,1.25f,1f,1f,true);
        Cap(main,"3","3",3f,1.25f,1f,1f,true);
        Cap(main,"4","4",4f,1.25f,1f,1f,true);
        Cap(main,"5","5",5f,1.25f,1f,1f,true);
        Cap(main,"6","6",6f,1.25f,1f,1f,true);
        Cap(main,"7","7",7f,1.25f,1f,1f,true);
        Cap(main,"8","8",8f,1.25f,1f,1f,true);
        Cap(main,"9","9",9f,1.25f,1f,1f,true);
        Cap(main,"0","0",10f,1.25f,1f,1f,true);
        Cap(main,"-","-",11f,1.25f,1f,1f,true);
        Cap(main,"=","=",12f,1.25f,1f,1f,true);
        Cap(main,"BACKSPACE","Back",13f,1.25f,2f,1f,false);
        Cap(main,"TAB","Tab",0f,2.25f,1.5f,1f,false);
        Cap(main,"Q","Q",1.5f,2.25f,1f,1f,false);
        Cap(main,"W","W",2.5f,2.25f,1f,1f,true);
        Cap(main,"E","E",3.5f,2.25f,1f,1f,false);
        Cap(main,"R","R",4.5f,2.25f,1f,1f,true);
        Cap(main,"T","T",5.5f,2.25f,1f,1f,true);
        Cap(main,"Y","Y",6.5f,2.25f,1f,1f,true);
        Cap(main,"U","U",7.5f,2.25f,1f,1f,false);
        Cap(main,"I","I",8.5f,2.25f,1f,1f,true);
        Cap(main,"O","O",9.5f,2.25f,1f,1f,true);
        Cap(main,"P","P",10.5f,2.25f,1f,1f,true);
        Cap(main,"[","[",11.5f,2.25f,1f,1f,true);
        Cap(main,"]","]",12.5f,2.25f,1f,1f,true);
        Cap(main,"\\","\\",13.5f,2.25f,1.5f,1f,true);
        Cap(main,"CAPSLOCK","Caps",0f,3.25f,1.75f,1f,true);
        Cap(main,"A","A",1.75f,3.25f,1f,1f,true);
        Cap(main,"S","S",2.75f,3.25f,1f,1f,true);
        Cap(main,"D","D",3.75f,3.25f,1f,1f,true);
        Cap(main,"F","F",4.75f,3.25f,1f,1f,true);
        Cap(main,"G","G",5.75f,3.25f,1f,1f,true);
        Cap(main,"H","H",6.75f,3.25f,1f,1f,true);
        Cap(main,"J","J",7.75f,3.25f,1f,1f,true);
        Cap(main,"K","K",8.75f,3.25f,1f,1f,true);
        Cap(main,"L","L",9.75f,3.25f,1f,1f,true);
        Cap(main,"SEMICOLON",";",10.75f,3.25f,1f,1f,true);
        Cap(main,"'","'",11.75f,3.25f,1f,1f,true);
        Cap(main,"ENTER","Enter",12.75f,3.25f,2.25f,1f,false);
        Cap(main,"SHIFT","Shift",0f,4.25f,2.25f,1f,true);
        Cap(main,"Z","Z",2.25f,4.25f,1f,1f,true);
        Cap(main,"X","X",3.25f,4.25f,1f,1f,true);
        Cap(main,"C","C",4.25f,4.25f,1f,1f,false);
        Cap(main,"V","V",5.25f,4.25f,1f,1f,true);
        Cap(main,"B","B",6.25f,4.25f,1f,1f,true);
        Cap(main,"N","N",7.25f,4.25f,1f,1f,true);
        Cap(main,"M","M",8.25f,4.25f,1f,1f,true);
        Cap(main,",",",",9.25f,4.25f,1f,1f,true);
        Cap(main,".",".",10.25f,4.25f,1f,1f,true);
        Cap(main,"/","/",11.25f,4.25f,1f,1f,true);
        Cap(main,"RSHIFT","R Shift",12.25f,4.25f,2.75f,1f,true);
        Cap(main,"CTRL","Ctrl",0f,5.25f,1.25f,1f,true);
        Cap(main,"LWIN","Win",1.25f,5.25f,1.25f,1f,false);
        Cap(main,"ALT","Alt",2.5f,5.25f,1.25f,1f,true);
        Cap(main,"SPACE","Space",3.75f,5.25f,6.25f,1f,true);
        Cap(main,"RALT","R Alt",10f,5.25f,1.25f,1f,true);
        Cap(main,"RWIN","Win",11.25f,5.25f,1.25f,1f,false);
        Cap(main,"APP","Menu",12.5f,5.25f,1.25f,1f,false);
        Cap(main,"RCTRL","R Ctrl",13.75f,5.25f,1.25f,1f,true);
        Cap(nav,"PRINTSCREEN","Prt",0f,0f,1f,1f,false);
        Cap(nav,"SCROLLLOCK","Scr",1f,0f,1f,1f,false);
        Cap(nav,"PAUSE","Paus",2f,0f,1f,1f,false);
        Cap(nav,"INS","Ins",0f,1.25f,1f,1f,true);
        Cap(nav,"HOME","Home",1f,1.25f,1f,1f,true);
        Cap(nav,"PGUP","PgUp",2f,1.25f,1f,1f,true);
        Cap(nav,"DEL","Del",0f,2.25f,1f,1f,true);
        Cap(nav,"END","End",1f,2.25f,1f,1f,true);
        Cap(nav,"PGDN","PgDn",2f,2.25f,1f,1f,true);
        Cap(nav,"UPARROW","↑",1f,4.25f,1f,1f,true);
        Cap(nav,"LEFTARROW","←",0f,5.25f,1f,1f,true);
        Cap(nav,"DOWNARROW","↓",1f,5.25f,1f,1f,true);
        Cap(nav,"RIGHTARROW","→",2f,5.25f,1f,1f,true);
        Cap(pad,"MOUSE3","M3",0f,0f,2f,1f,true);
        Cap(pad,"NUMLOCK","Num",0f,1.25f,1f,1f,false);
        Cap(pad,"KP_DIVIDE","/",1f,1.25f,1f,1f,true);
        Cap(pad,"KP_MULTIPLY","*",2f,1.25f,1f,1f,true);
        Cap(pad,"KP_MINUS","−",3f,1.25f,1f,1f,true);
        Cap(pad,"KP_7","7",0f,2.25f,1f,1f,true);
        Cap(pad,"KP_8","8",1f,2.25f,1f,1f,true);
        Cap(pad,"KP_9","9",2f,2.25f,1f,1f,true);
        Cap(pad,"KP_PLUS","+",3f,2.25f,1f,2f,true);
        Cap(pad,"KP_4","4",0f,3.25f,1f,1f,true);
        Cap(pad,"KP_5","5",1f,3.25f,1f,1f,true);
        Cap(pad,"KP_6","6",2f,3.25f,1f,1f,true);
        Cap(pad,"KP_1","1",0f,4.25f,1f,1f,true);
        Cap(pad,"KP_2","2",1f,4.25f,1f,1f,true);
        Cap(pad,"KP_3","3",2f,4.25f,1f,1f,true);
        Cap(pad,"KP_ENTER","Ent",3f,4.25f,1f,2f,true);
        Cap(pad,"KP_0","0",0f,5.25f,2f,1f,true);
        Cap(pad,"KP_DEL",".",2f,5.25f,1f,1f,true);

        var editor=Block(workspace,"km-editor");
        _title=TextLine(editor,"km-title","");
        _detail=TextLine(editor,"km-detail","");
        _feedback=TextLine(editor,"km-feedback","");
        var buttons=Block(editor,"km-buttons");
        _accept=Button(buttons,"km-command",-3,null);
        _accept.AddClass("primary");
        _acceptText=TextLine(_accept,"km-caption","");
        _cancel=Button(buttons,"km-command",-4,null);
        TextLine(_cancel,"km-caption",NLWText.Get("nlw.ui.8fbe9b75cbdf"));
        _restore=Button(buttons,"km-command",-5,null);
        TextLine(_restore,"km-caption",NLWText.Get("nlw.ui.a6965dff7e42"));
        _reset=Button(buttons,"km-command",-6,null);
        TextLine(_reset,"km-caption",NLWText.Get("nlw.ui.d449496dd3ee"));
        Refresh("");
    }
    public override void Tick()
    {
        base.Tick();
        if(!IsVisible)return;
        float width=Box.Rect.Width*ScaleFromScreen;
        if(width!=_width)
        {
            _width=width;
            SetClass("compact",width<904f);
            SetClass("narrow",width<590f);
        }
        else if(!_positioned && _list.Box.Rect.Height>0f && _list.ScrollSize.y>0f)
        {
            _list.ScrollIntoView(_items.Children.First().Box.Rect);
            _positioned=true;
        }
        if(_revision!=NLWKeys.Revision())SelectRow(-1);
    }
    private void SelectRow(int id)
    {
        _selected=id;
        _swap=-1;
        _resetting=false;
        Refresh("");
    }
    public void Choose(NLWKeyButton button)
    {
        int id=button.ActionId;
        if(id>=0){SelectRow(id);return;}
        if(id==-2){_swap=-1;Refresh(NLWText.Get("nlw.ui.1db39ce84f9f"));return;}
        if(id==-4){SelectRow(_resetting || _swap>=0?_selected:-1);return;}
        if(id==-6){_resetting=true;_swap=-1;Refresh("");return;}
        if(id==-3)
        {
            if(_resetting)Finish(NLWKeys.Reset());
            else if(_swap>=0)Finish(NLWKeys.Assign(_selected,NLWKeys.Key(_swap),_swap));
            return;
        }
        if(_resetting)return;
        if(_selected<0)
        {
            int bound=NLWKeys.Find(button.Code);
            if(bound<0){Refresh(NLWText.Get("nlw.ui.475c26c6bcfc"));return;}
            SelectRow(bound);
            _list.ScrollIntoView(_rows[bound].Box.Rect);
            return;
        }
        var code=id==-5?NLWKeys.DefaultKey(_selected):button.Code;
        _swap=NLWKeys.Find(code);
        if(_swap==_selected){SelectRow(_selected);return;}
        if(_swap>=0){Refresh("");return;}
        Finish(NLWKeys.Assign(_selected,code,-1));
    }
    private void Finish(bool ok)
    {
        var success=_resetting?NLWText.Get("nlw.ui.a3b54c4f6c63"):NLWText.Get("nlw.ui.1cbb86c1ed6c");
        _resetting=false;
        _swap=-1;
        Refresh(ok?success:NLWText.Get("nlw.ui.c03d1a0dc867"));
    }
    private void Refresh(string message)
    {
        _revision=NLWKeys.Revision();
        bool confirm=_resetting || _swap>=0;
        bool selected=_selected>=0;
        for(int i=0;i<NLWKeys.Count;i++)
        {
            var row=_rows[i];
            row.Badge.Text=NLWKeys.Display(i);
            row.SetClass("selected",i==_selected);
            row.SetClass("changed",NLWKeys.Changed(i));
            row.Tooltip=_titles[i]+"   ·   "+row.Badge.Text;
        }
        foreach(var cap in _caps)
        {
            int id=NLWKeys.Find(cap.Code);
            cap.SetClass("bound",id>=0);
            cap.SetClass("selected",selected && id==_selected);
            cap.SetClass("pending",_swap>=0 && id==_swap);
            cap.Tooltip=id>=0?_titles[id]:cap.ActionId==-2?NLWText.Get("nlw.ui.1db39ce84f9f"):NLWKeys.Caption(cap.Code);
        }
        _title.Text=_resetting?NLWText.Get("nlw.ui.78e41882dc1f"):selected?_titles[_selected]+"   ·   "+NLWKeys.Display(_selected):NLWText.Get("nlw.ui.b19eb1785c37");
        _detail.Text=_resetting?NLWText.Get("nlw.ui.10e201bd246f"):
            _swap>=0?_titles[_swap]+"   "+NLWKeys.Display(_swap)+"  →  "+NLWKeys.Display(_selected):
            selected?NLWText.Get("nlw.ui.5c4b8c9d923f"):NLWText.Get("nlw.ui.7ee2417dcc7a");
        _feedback.Text=message;
        _acceptText.Text=_resetting?NLWText.Get("nlw.ui.d449496dd3ee"):NLWText.Get("nlw.ui.77b1366a5cc9");
        _accept.SetClass("hidden",!confirm);
        _cancel.SetClass("hidden",!selected && !confirm);
        _restore.SetClass("hidden",confirm || !selected || !NLWKeys.Changed(_selected));
        _reset.SetClass("hidden",confirm);
    }
}

public sealed class NLWServicePage : Panel
{
	private Sandbox.SpawnMenuSearchEntry _search;
	private string _filter;
	private Panel _grid;
	private bool _admin;
	public NLWServicePage()
	{
		AddClass("nlw-kit-page");
		StyleSheet.Load("ui/nlw_service.scss");
		_search=AddChild<Sandbox.SpawnMenuSearchEntry>();
		_search.AddClass("nlw-kit-search");
		_grid=AddChild<Panel>();
		_grid.AddClass("nlw-kit-grid");
	}
	public override void Tick()
	{
		base.Tick();
		var query=_search.Value??"";
		var admin=Permissions.Has(Connection.Local,Permissions.Admin);
		if(query==_filter && admin==_admin)return;
		_filter=query;
		_admin=admin;
		_grid.DeleteChildren();
		AddBay("northline_pump",NLWText.Get("nlw.ui.02361b8152c3"));
		AddBay("northline_lift",NLWText.Get("nlw.ui.fbd05fdf2830"));
		AddBay("northline_field",NLWText.Get("nlw.ui.d760940dddd2"));
		AddTool("wrench",NLWText.Get("nlw.ui.419c58711258"),NLWText.Get("nlw.ui.f8901a57fd68"));
		AddTool("can",NLWText.Get("nlw.ui.fc1049837ee2"),NLWText.Get("nlw.ui.14b1a55c7968"));
		AddTool("sponge",NLWText.Get("nlw.ui.8941ae9095cb"),NLWText.Get("nlw.ui.379ff814f7d2"));
		AddTool("admin",NLWText.Get("nlw.ui.fff58c947ff9"),NLWText.Get("nlw.ui.66bc0ffe221f"));
	}
	private bool Matches(string title)=>string.IsNullOrWhiteSpace(_filter)||title.Contains(_filter,StringComparison.OrdinalIgnoreCase);
	private void AddBay(string id,string title)
	{
		if(!Matches(title))return;
		var tile=_grid.AddChild<Panel>();
		tile.AddClass("nlw-kit-item");
		var preview=tile.AddChild<Panel>();
		preview.AddClass("preview");
		preview.Style.Set("background-image","url(vehicles/nlw/"+id+".png)");
		var label=tile.AddChild<Label>();
		label.AddClass("title");
		label.Text=title;
		var card=preview.AddChild<Sandbox.SpawnMenuIcon>();
		card.Ident="entity:registrations/nlw/"+id+".sent";
		card.Icon="vehicles/nlw/"+id+".png";
		card.Title=title;
		card.HideText=true;
		card.Tooltip=title;
		card.AddClass("nlw-kit-entity");
	}
	private void AddTool(string id,string title,string hint)
	{
		if(!Matches(title) || (id=="admin" && !_admin))return;
		var card=_grid.AddChild<NLWKitCard>();
		card.ItemId=id;
		card.AddClass("nlw-kit-item");
		card.AddClass(id);
		card.Tooltip=title+" · "+hint;
		var preview=card.AddChild<Panel>();
		preview.AddClass("preview");
		var picture=preview.AddChild<Panel>();
		picture.AddClass("thumb");
		picture.Style.Set("background-image","url(vehicles/nlw/service/nlw_"+id+".png)");
		if(id=="admin")
		{
			var badge=preview.AddChild<IconPanel>();
			badge.Text="star";
			badge.AddClass("admin-badge");
		}
		var label=card.AddChild<Label>();
		label.AddClass("title");
		label.Text=id=="admin"?NLWText.Get("nlw.ui.2206b8260124"):title;
	}
}

public sealed class NLWKitCard : Panel
{
	public string ItemId { get; set; }
	protected override void OnClick(MousePanelEvent e)
	{
		e.StopPropagation();
		if(e.MouseButton==MouseButtons.Left)NLWRoadKit.TakeTool(ItemId);
	}
}

public sealed class NLWJobTarget
{
	public int Job;
	public Component Part;
	public int Wheel;
}

[Title("#nlw.ui.5c8f92b4a0b7"),Icon("build")]
public sealed class NLWRoadKit : BaseSandboxWeapon
{
	private const float Capacity = 20f;
	private const float Reach = 115f;
	private const float Duration = 2.4f;

	[Property] public int Kind { get; set; }
	[Sync( SyncFlags.FromHost )] public float Liters { get; private set; }
	[Sync( SyncFlags.FromHost )] public int Uses { get; private set; } = 5;
	[Sync( SyncFlags.FromHost )] private int Working { get; set; }
	[Sync( SyncFlags.FromHost )] private float Started { get; set; }
	private NLWJobTarget _target;
	private float _nextCheck;
	private string _hint;
	private float _nextHint;

	[Rpc.Host]
	public static void TakeTool( string id )
	{
		if(id!="wrench" && id!="admin" && id!="can" && id!="sponge")return;
		if ( id == "admin" && !Permissions.Has( Rpc.Caller, Permissions.Admin ) ) return;
		var player = Player.FindForConnection( Rpc.Caller );
		if ( !player.IsValid() || player.Health<=0f || player.IsSeated ) return;
		var inventory = player.GetComponent<PlayerInventory>();
		if ( !inventory.IsValid() ) return;
		var path=id switch
		{
			"wrench" => "vehicles/nlw/service/nlw_wrench.prefab",
			"can" => "vehicles/nlw/service/nlw_can.prefab",
			"sponge" => "vehicles/nlw/service/nlw_sponge.prefab",
			"admin" => "vehicles/nlw/service/nlw_admin.prefab",
			_ => ""
		};
		var item = inventory.Weapons.FirstOrDefault( w => w.GameObject.PrefabInstanceSource == path );
		if ( item.IsValid() ) inventory.SwitchWeapon( item );
		else inventory.Pickup( path );
	}

	private bool Allowed( Player player ) => player.IsValid() && player.Health>0f && !player.IsSeated &&
		player.GetComponent<PlayerInventory>()?.ActiveWeapon == this &&
		(Kind != 1 || Permissions.Has( player.Network.Owner, Permissions.Admin ));

	protected override bool OnCanPickup( BaseInventoryComponent inventory ) =>
		(Kind != 1 || Permissions.Has( inventory.Network.Owner, Permissions.Admin )) && base.OnCanPickup( inventory );

	protected override void OnControl()
	{
		if ( Input.Pressed( "attack1" ) && Working == 0 ) StartWork();
	}

	public override void PrimaryAttack() { }
	public override void SecondaryAttack() { }

	[Rpc.Host( NetFlags.OwnerOnly )]
	private void StartWork()
	{
		if ( Working != 0 || !HasOwner || Owner.Network.Owner != Rpc.Caller || !Allowed( Owner ) ) return;
		_target = Aim( Owner );
		if ( _target==null || _target.Job == 0 ) return;
		Started = Time.Now;
		Working = _target.Job;
		_nextCheck = Time.Now + 0.1f;
	}

	private NLWJobTarget Aim( Player player )
	{
		var eye = player.EyeTransform;
		var trace = Scene.Trace.Ray( eye.Position, eye.Position + eye.Forward * Reach )
			.IgnoreGameObjectHierarchy( player.GameObject ).WithoutTags( "trigger" ).Run();
		var hit = trace.GameObject;
		_hint = Kind switch
		{
			2 => NLWText.Get("nlw.ui.5f9262b4acde"),
			3 => NLWText.Get("nlw.ui.b3972a3c1546"),
			_ => NLWText.Get("nlw.ui.183a6c1723bd")
		};
		var pump=hit.IsValid()?hit.GetComponentInParent<NorthlineBay>():null;
		if(Kind==2 && pump.IsValid() && pump.Pump && pump.Active)
		{
			if ( Liters >= Capacity - 0.001f ) { _hint = NLWText.Get("nlw.ui.dae56f5197f3"); return null; }
			_hint = NLWText.Get("nlw.ui.0ab24c8cba03");
			return new NLWJobTarget { Job=3, Part=pump, Wheel=-1 };
		}

		var car = hit.IsValid() ? hit.GetComponentInParent<NLWDrive>() : null;
		var wrench = (Kind==0 || Kind==1);
		var admin = Kind == 1;
		var wheel = -1;
		if ( !car.IsValid() && wrench )
		{
			var distance = trace.Hit ? trace.Distance : Reach;
			foreach ( var nearby in Scene.GetAllComponents<NLWDrive>() )
			{
				if ( !nearby.Active || nearby.WorldPosition.Distance( eye.Position ) > Reach + 220f ) continue;
				wheel = nearby.AimAtWheel( eye.Position, eye.Forward, distance );
				if ( wheel < 0 ) continue;
				car = nearby;
				break;
			}
		}
		if ( !car.IsValid() || !car.Active ) return null;
		if ( car.Body.Velocity.Length > 20f ) { _hint = NLWText.Get("nlw.ui.885fa0315a33"); return null; }
		if ( car.Service.IsValid() && car.Service.Dock.IsValid() ) { _hint = NLWText.Get("nlw.ui.ca027ff8694d"); return null; }

		if ( Kind == 3 )
		{
			if ( Uses <= 0 || !car.NeedsWash ) { _hint = NLWText.Get("nlw.ui.ae9b1a279d49"); return null; }
			_hint = NLWText.Get("nlw.ui.3560e5c0ac48");
			return new NLWJobTarget { Job=5, Part=car, Wheel=-1 };
		}
		if ( Kind == 2 )
		{
			if ( Liters <= 0f ) { _hint = NLWText.Get("nlw.ui.8502cd5acdb8"); return null; }
			if ( car.TankExploded || car.TankIntegrity <= 0f ) { _hint = NLWText.Get("nlw.ui.2c12c3973b01"); return null; }
			if ( car.FuelFraction >= 0.99999f ) { _hint = NLWText.Get("nlw.ui.7bbdfe5cb6c1"); return null; }
			_hint = NLWText.Get("nlw.ui.222e4dcae667")+$"{car.FuelFraction:P0}";
			return new NLWJobTarget { Job=4, Part=car, Wheel=-1 };
		}
		if ( !wrench ) return null;
        if(car.ModuleDamage && !car.TankExploded && !car.OnFire && !car.IntakeUnderwater)
        {
            _hint=NLWText.Get("nlw.ui.25a1581fae83");
            return new NLWJobTarget { Job=1, Part=car, Wheel=-1 };
        }
		if ( wheel < 0 ) wheel = car.AimAtWheel( eye.Position, eye.Forward, MathF.Min( Reach, trace.Distance + 18f ) );
		if ( wheel >= 0 )
		{
			if ( !car.NeedsAlignment( wheel, admin ) ) { _hint = NLWText.Get("nlw.ui.a50b7d60ba00"); return null; }
			_hint = admin ? NLWText.Get("nlw.ui.3e60f84f67df") : NLWText.Get("nlw.ui.3199f2041e4b");
			return new NLWJobTarget { Job=2, Part=car, Wheel=wheel };
		}
		if ( car.Service.IsValid() && !car.Service.EngineAccessible )
		{
			_hint = car.EngineCenter.x < 0f ? NLWText.Get("nlw.ui.575eb3ba6ad2") : NLWText.Get("nlw.ui.139e0ff1fcf6");
			return null;
		}
		if ( !car.AimAtEngine( eye.Position, eye.Forward, Reach ) ) return null;
		if(car.TankExploded || car.IntakeUnderwater || car.OnFire)return null;
		if ( admin ? car.EngineHealth >= 100f : !car.EngineFailed )
		{
			_hint = NLWText.Get("nlw.ui.105f4ed98193")+$"{car.EngineHealth:0}%   •   "+(admin ? NLWText.Get("nlw.ui.a704ca3760e2") : NLWText.Get("nlw.ui.0caac0781e99"));
			return null;
		}
		_hint = admin ? NLWText.Get("nlw.ui.4bbbb6ea9c16") : NLWText.Get("nlw.ui.c07ecefbb0af");
		return new NLWJobTarget { Job=1, Part=car, Wheel=-1 };
	}

	protected override void OnUpdate()
	{
		base.OnUpdate();
		UpdateRoadDisplay();
		if ( !Networking.IsHost || Working == 0 || Time.Now < _nextCheck ) return;
		_nextCheck = Time.Now + 0.1f;
		if ( !HasOwner || !Allowed( Owner ) || _target==null || !_target.Part.IsValid() || !SameTarget(Aim(Owner)) )
		{
			Working = 0;
			return;
		}
		if ( Time.Now - Started < Duration ) return;

		Working = 0;
		FinishJob();
	}
	private void FinishJob()
	{
		if(!Networking.IsHost || _target==null || !_target.Part.IsValid())return;
		var car = _target.Part as NLWDrive;
		switch ( _target.Job )
		{
			case 1:
				car.RepairHydrolock();
				if(car.ModuleDamage){car.RepairModules();break;}
				car.EngineHealth = Kind == 1 ? 100f : Game.Random.Int( 10, 25 );
				break;
			case 2:
				car.AlignWheel( _target.Wheel, Kind == 1 );
				break;
			case 3:
				Liters = Capacity;
				break;
			case 4:
				Liters = MathF.Max( 0f, Liters - car.AcceptGasoline( Liters ) );
				break;
			case 5:
				car.NorthlineWash();
				Uses--; if ( Uses == 0 ) Owner.GetComponent<PlayerInventory>().Remove( this );
				break;
		}
	}

	
	private SkinnedModelRenderer _handBody;
	private NLWGrip _grip;
	private GameObject _viewTool;
	public override string InventoryIconOverride => Kind switch
	{
		3 => "vehicles/nlw/service/nlw_sponge.png",
		2 => "vehicles/nlw/service/nlw_can.png",
		1 => "vehicles/nlw/service/nlw_admin.png",
		_ => "vehicles/nlw/service/nlw_wrench.png"
	};

	private float Progress => Working == 0 ? 0f : Math.Clamp( (Time.Now - Started) / Duration, 0f, 1f );
	private float ReachAmount => MathF.Sin( MathF.PI * Math.Clamp( MathF.Min( Progress, 1f - Progress ) * 2.5f, 0f, 0.5f ) );
	private float StrokeAmount => ReachAmount * MathF.Sin( Progress * MathF.PI * 8f );

	
	private GameObject Attach( GameObject parent, bool view )
	{
		var obj = Scene.CreateObject( false );
		obj.Name = $"Northline {Kind}";
		obj.Flags |= GameObjectFlags.NotNetworked | GameObjectFlags.NotSaved;
		obj.SetParent( parent, false );
		var source = DroppedGameObject.GetComponent<ModelRenderer>( true );
		var renderer = obj.Components.Create<ModelRenderer>();
		renderer.Model = source.Model;
		renderer.Tint = source.Tint;
		if ( view ) renderer.RenderType = ModelRenderer.ShadowRenderType.Off;
		if ( view && Kind == 2 ) obj.LocalScale = Vector3.One * 0.64f;
		obj.Enabled = true;
		return obj;
	}

	protected override void CreateWorldModel()
	{
		if ( Networking.IsHost ) IsDropped = false;
		if ( !HolderRenderer.IsValid() ) return;
		var grip = HolderRenderer.GetBoneObject( "hand_R" );
		if ( grip.IsValid() ) WorldModel = Attach( grip, false );
	}

	

	private bool SameTarget(NLWJobTarget current)
	{
		return current!=null && _target!=null && current.Job==_target.Job && current.Part==_target.Part && current.Wheel==_target.Wheel;
	}
	private Vector3 MotionOffset()
	{
		if(Working==4)return new Vector3(1,5,-1)*ReachAmount;
		if(Working==3)return new Vector3(1,2,1)*ReachAmount;
		if(Working==5)return new Vector3(0f,4f*StrokeAmount+3f*ReachAmount,1.6f*ReachAmount*MathF.Cos(Progress*MathF.PI*8f));
		return new Vector3(1,2,0)*ReachAmount;
	}
	private Angles MotionTurn()
	{
		if(Working==4)return new Angles(2,0,-7)*ReachAmount;
		if(Working==3)return new Angles(0,-5,4)*ReachAmount;
		if(Working==5)return new Angles(0,4,4)*StrokeAmount;
		return new Angles(4,-4,14)*StrokeAmount;
	}
	private GameObject _display;
	private Label _name;
	private Label _message;
	private Panel _bar;
	private void UpdateRoadDisplay()
	{
		if(!HasOwner || !Owner.IsValid() || Owner.IsProxy || !IsActive || Owner.IsSeated || SpawnMenuHost.IsOpen)
		{
			if(_display.IsValid())CloseRoadDisplay();
			return;
		}
		if(!_display.IsValid())
		{
			_display=Scene.CreateObject();
			_display.Name=NLWText.Get("nlw.ui.5c8f92b4a0b7");
			_display.Flags|=GameObjectFlags.NotNetworked|GameObjectFlags.NotSaved;
			var screen=_display.Components.Create<ScreenPanel>();
			screen.ZIndex=140;
			var hud=screen.GetPanel().AddChild<Panel>();
			hud.AddClass("nlw-kit-hud");
			hud.StyleSheet.Load("ui/nlw_service.scss");
			_name=hud.AddChild<Label>();
			_name.AddClass("tool-name");
			_message=hud.AddChild<Label>();
			_bar=hud.AddChild<Panel>();
			_bar.AddClass("progress");
			_nextHint=0f;
		}
		if(Time.Now>=_nextHint || _hint==null)
		{
			_nextHint=Time.Now+0.1f;
			Aim(Owner);
		}
		var message = Working switch
		{
			3 => NLWText.Get("nlw.ui.9fb89aca3e60"),
			4 => NLWText.Get("nlw.ui.ca04beaf4384"),
			1 => NLWText.Get("nlw.ui.3caba72f406d"),
			2 => NLWText.Get("nlw.ui.38d76876a4f8"),
			5 => NLWText.Get("nlw.ui.7d36abc7463a"),
			_ => _hint
		};
		var label = Kind switch
		{
			2 => NLWText.Get("nlw.ui.a8f8f2ed9990")+$"{Liters:0.##}"+NLWText.Get("nlw.ui.4219df3d3405"),
			3 => NLWText.Get("nlw.ui.d358170b66ec")+$"{Uses} / 5",
			1 => NLWText.Get("nlw.ui.fff58c947ff9"),
			_ => NLWText.Get("nlw.ui.419c58711258")
		};
		
		_name.Text=label;
		_message.Text=message;
		_bar.Style.Set("width",((int)(Progress*100f)).ToString()+"%");
	}
	private void CloseRoadDisplay()
	{
		if(_display.IsValid())_display.Destroy();
		RemoveKitView();
		_display=null;
	}
	public override bool IsInUse()=>Working!=0;
	protected override void OnHolstered()
	{
		if(Networking.IsHost)Working=0;
		ReleaseHand();
		CloseRoadDisplay();
		base.OnHolstered();
	}
	private SkinnedModelRenderer _viewArms;
	private GameObject _viewWrist;
	private NLWGrip _viewGrip;
	private Rotation _restAxis;
	private Vector3 _wristAtRest;
	private void RemoveKitView()
	{
		if(_viewArms.IsValid())_viewArms.GameObject.Destroy();
		_viewArms=null;
		_viewWrist=null;
		_viewTool=null;
		_viewGrip=null;
	}
	private void PlaceKit(Transform eye)
	{
		if(!DroppedGameObject.IsValid())return;
		if(!_viewArms.IsValid())
		{
			var obj=Scene.CreateObject(false);
			obj.Name=NLWText.Get("nlw.ui.ca0944585801");
			obj.Flags|=GameObjectFlags.NotNetworked|GameObjectFlags.NotSaved;
			obj.WorldTransform=eye;
			_viewArms=obj.Components.Create<SkinnedModelRenderer>();
			_viewArms.Model=Model.Load("weapons/shared/first_person/v_first_person_arms_human.vmdl");
			_viewArms.UseAnimGraph=false;
			_viewArms.CreateBoneObjects=true;
			_viewArms.RenderType=ModelRenderer.ShadowRenderType.Off;
			obj.Enabled=true;
		}
		if(!_viewWrist.IsValid() || !_viewTool.IsValid() || _viewGrip==null)
		{
			var left=_viewArms.GetBoneObject("clavicle_L");
			if(left.IsValid())
			{
				left.Flags|=GameObjectFlags.ProceduralBone;
				left.LocalScale=new Vector3(0.001f);
			}
			var wrist=_viewArms.GetBoneObject("hand_R");
			var forearm=_viewArms.GetBoneObject("arm_lower_R");
			if(!wrist.IsValid() || !forearm.IsValid())return;
			_viewGrip=NLWGrip.Create(_viewArms,false);
			if(_viewGrip==null)return;
			_viewWrist=wrist;
			_viewWrist.Flags|=GameObjectFlags.ProceduralBone;
			var bones=_viewArms.Model.Bones;
			_wristAtRest=bones.GetBone("hand_R").LocalTransform.Position;
			var elbow=bones.GetBone("arm_lower_R").LocalTransform.Position;
			_restAxis=Rotation.LookAt((_wristAtRest-elbow).Normal,Vector3.Up);
			_viewTool=Attach(_viewWrist,true);
		}
		var can=Kind==2;
		var wash=Kind==3;
		var pour=Working==4?ReachAmount:0f;
		var target=can?new Vector3(26,-9,-5):wash?new Vector3(22,-8,-6):new Vector3(20,-8,-7);
		var offset=MotionOffset();
		if(Working==4)offset=new Vector3(1,2,-1)*pour;
		var hand=Rotation.FromPitch(can?0f:-10f)*MotionTurn().ToRotation();
		var basis=Rotation.LookAt(can?Rotation.FromPitch(80f-pour*69f)*Vector3.Forward:Vector3.Forward,wash?Vector3.Down:Vector3.Left);
		var wristRotation=eye.Rotation*hand*basis*_viewGrip.NeutralBasis.Inverse;
		var gripPoint=_viewGrip.PalmOffset+_viewGrip.NeutralBasis*new Vector3(0.7f,0f,wash?1.05f:0.64f);
		var anchor=eye.PointToWorld(target+offset)-wristRotation*gripPoint;
		var axis=eye.Rotation*Rotation.LookAt(new Vector3(1,0.32f,0.36f).Normal,Vector3.Up)*_restAxis.Inverse;
		_viewArms.WorldTransform=new Transform(anchor-axis*_wristAtRest,axis);
		_viewWrist.WorldTransform=new Transform(anchor,wristRotation);
		var orient=can?Rotation.FromPitch(105f*pour):wash?Rotation.FromYaw(90f):Rotation.FromPitch(22f+16f*ReachAmount)*Rotation.FromRoll(90f);
		_viewTool.LocalRotation=_viewGrip.NeutralBasis*basis.Inverse*orient;
		_viewTool.LocalPosition=gripPoint+(can?_viewTool.LocalRotation*Vector3.Down*12.67f:Vector3.Zero);
	}
	protected override void OnPreRender()
	{
		base.OnPreRender();
		var first = HasOwner && Owner.IsValid() && !Owner.IsProxy && Owner.Controller.IsValid()
			&& !Owner.Controller.ThirdPerson;
		if(WorldModel.IsValid())
		{
			var model=WorldModel.GetComponent<ModelRenderer>();
			var mode=first?ModelRenderer.ShadowRenderType.ShadowsOnly:ModelRenderer.ShadowRenderType.On;
			if(model.IsValid() && model.RenderType!=mode)model.RenderType=mode;
		}
		if(!_display.IsValid() || !first)
		{
			if(_viewArms.IsValid())RemoveKitView();
			return;
		}
		PlaceKit(Owner.EyeTransform);
	}

	protected override void UpdateBodyAnimations( SkinnedModelRenderer body )
	{
		base.UpdateBodyAnimations( body );
		if ( !HasOwner || !IsActive || !WorldModel.IsValid() ) { ReleaseHand(); return; }
		if ( _handBody != body ) ReleaseHand();
		_handBody = body;
		if(_grip==null)_grip=NLWGrip.Create(body,false);
		if ( _grip is null ) return;
		var eye = Owner.EyeTransform;
		var yaw = eye.Rotation.Angles().WithPitch( 0f ).ToRotation();
		var offset=MotionOffset(); var turn=MotionTurn();
		var carry = Kind == 2;
		var wash = Kind == 3;
		var reach = ReachAmount;
		var rest = eye.Position + yaw * (carry ? new Vector3( 3, -15, -32 ) : new Vector3( 15, -12, -18 ));
		var work = eye.Position + yaw * new Vector3( 0, -10, -10 ) + eye.Rotation * (Vector3.Forward * 25f + offset);
		var center = Vector3.Lerp( rest, work, reach );
		var pitch = Math.Clamp( eye.Rotation.Angles().pitch, -45f, 65f );
		var aim = yaw * Rotation.FromPitch( carry ? 0f : MathX.Lerp( -12f, pitch * 0.53f - 10f, reach ) ) * turn.ToRotation();
		var fingers = carry ? Rotation.FromPitch( 80f - reach * 69f ) * Vector3.Forward : Vector3.Forward;
		var normal = wash ? Vector3.Down : Vector3.Left;
		var basis = Rotation.LookAt( fingers, normal );
		var wrist = aim * basis * _grip.NeutralBasis.Inverse;
		var gripPoint = _grip.PalmOffset + _grip.NeutralBasis * new Vector3( 0.7f, 0f, wash ? 1.65f : 1.05f );
		var orientation = carry ? Rotation.FromPitch( Working == 4 ? 105f * reach : 0f )
			: wash ? Rotation.FromYaw( 90f ) : Rotation.FromPitch( 22f + 16f * reach ) * Rotation.FromRoll( 90f );
		WorldModel.LocalRotation = _grip.NeutralBasis * basis.Inverse * orientation;
		WorldModel.LocalPosition = gripPoint + (carry ? WorldModel.LocalRotation * Vector3.Down * 19.8f : Vector3.Zero);
		var pose = new Transform( center - wrist * gripPoint, wrist );
		body.Animation.Parameters.TrySet( "ik.hand_right", body.WorldTransform.ToLocal( pose ) );
		body.Animation.Parameters.TrySet( "ik.hand_right.enabled", true );
	}

	private void ReleaseHand()
	{
		_grip?.Release();
		_grip = null;
		if ( _handBody.IsValid() ) _handBody.Animation.Parameters.TrySet( "ik.hand_right.enabled", false );
		_handBody = null;
	}

	protected override void OnDisabled()
	{
		ReleaseHand();
		if ( Networking.IsHost ) Working = 0;
		CloseRoadDisplay();
		base.OnDisabled();
	}

	
}
