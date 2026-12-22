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

[Title( "Northline" ), Order( 2110 ), Icon( "directions_car" )]
public sealed class NLWVehiclePage : Sandbox.BaseSpawnMenu
{
    private NLWRevision _menuRevision;
    public override void Tick()
    {
        if(IsVisible && _menuRevision!=NLWRevision.Current())RebuildOptions();
        base.Tick();
    }

    protected override void Rebuild()
    {
        _menuRevision=NLWRevision.Current();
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
        AddOption( "settings", NLWText.Get("nlw.ui.985b5e0f2ccf"), BuildGroup25 );
        AddOption( "videocam", NLWText.Get("nlw.ui.6ead404d34b4"), BuildGroup26 );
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
    private Panel BuildGroup25() => Options( false );
    private Panel BuildGroup26() => Options( true );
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

    private Panel Options( bool camera )
    {
        var pane = new Sandbox.UISettingsPane();
        pane.Title = camera ? NLWText.Get("nlw.ui.6ead404d34b4") : NLWText.Get("nlw.ui.22d826b3131d");
        AttachSettings( pane, camera );
        return pane;
    }

    private async System.Threading.Tasks.Task AttachSettings( Sandbox.UISettingsPane pane, bool camera )
    {
        for ( int i=0; i<120; i++ )
        {
            System.Threading.Tasks.Task tick=Task.Delay( 16 );
            await tick;
            if ( !pane.IsValid ) return;
            var body=pane.Descendants.FirstOrDefault(x=>x.HasClass("settings-body"));
            if ( body==null ) continue;
            var sheet=body.AddChild<Sandbox.UISheet>();
            if(camera) sheet.Target=new NLWCameraSettings();
            else sheet.Target=new NLWVehicleSettings();
            if ( !camera && Networking.IsHost )
            {
                NLWSpawnRules.Install();
                var access=body.AddChild<Label>();
                access.Text=NLWText.Get("nlw.ui.13c3fc48b976");
                access.AddClass("section-header");
                var spawn=body.AddChild<Sandbox.UISheet>();
                spawn.AddClass("nlw-spawn-rule");
                spawn.StyleSheet.Load("ui/nlw_spawn.scss");
                spawn.Target=new NLWSpawnSettings();
            }
            if ( !camera )
            {
                var heading=body.AddChild<Label>();
                heading.Text=NLWText.Get("nlw.ui.8f46f2187417");
                heading.AddClass("section-header");
                var hint=body.AddChild<Label>();
                hint.Text=NLWText.Get("nlw.ui.2807f34f2df9");
                hint.AddClass("note");
                var audio=body.AddChild<Sandbox.UISheet>();
                audio.Target=new NLWAudioSettings();
                var damage=body.AddChild<Label>();
                damage.Text=NLWText.Get("nlw.ui.15de995258d4");
                damage.AddClass("section-header");
            }
            if ( !camera && Networking.IsHost )
            {
                var server=body.AddChild<Sandbox.UISheet>();
                server.Target=new NLWImpactSettings();
            }
            if ( !camera && !Networking.IsHost )
            {
                var note=body.AddChild<Label>();
                note.Text=NLWText.Get("nlw.ui.6703ed3adf5b");
                note.AddClass("note");
            }
            return;
        }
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
        }
        _craft.CameraSetup(camera);
    }
}

public sealed class NLWCameraSettings
{
    [Property, Title( "#nlw.ui.7f5a5b9dff2c" ), Order( 0 ), Range( 0.8f, 1.6f ), Step( 0.05f )]
    public float Distance { get => NLWPreferences.Read( 0 ); set => NLWPreferences.Set( 0, value ); }
    [Property, Title( "#nlw.ui.e2b07a3dc55e" ), Order( 1 ), Range( -12f, 40f ), Step( 1f )]
    public float Height { get => NLWPreferences.Read( 1 ); set => NLWPreferences.Set( 1, value ); }
    [Property, Title( "#nlw.ui.036a76cb9b4a" ), Order( 2 ), Range( -12f, 20f ), Step( 1f )]
    public float FieldOfView { get => NLWPreferences.Read( 2 ); set => NLWPreferences.Set( 2, value ); }
    [Property, Title( "#nlw.ui.aad66ca9420f" ), Order( 3 ), Range( 0f, 1f ), Step( 0.05f )]
    public float Motion { get => NLWPreferences.Read( 3 ); set => NLWPreferences.Set( 3, value ); }
    [Property, Title( "#nlw.ui.29e92d6e0820" ), Order( 4 )]
		[Description( "#nlw.ui.904f0381b0c8" )]
    public bool DriftMode { get => NLWPreferences.Read( 4 ) > 0f; set => NLWPreferences.Set( 4, value ? 1f : 0f ); }
    [Property, Title( "#nlw.ui.778828ee0582" ), Order( 5 ), Range( 0f, 12f ), Step( 0.5f )]
		[Description( "#nlw.ui.30ac38aa9856" )]
    public float Recenter { get => NLWPreferences.Read( 5 ); set => NLWPreferences.Set( 5, value ); }
    [Property, Title( "#nlw.ui.d62722e1e971" ), Order( 6 )]
    public bool ReverseView { get => NLWPreferences.Read( 6 ) > 0f; set => NLWPreferences.Set( 6, value ? 1f : 0f ); }
    [Property, Title( "#nlw.ui.313169460234" ), Order( 7 ), Range( 0f, 1.5f ), Step( 0.05f )]
    public float CockpitEffects { get => NLWPreferences.Read( 7 ); set => NLWPreferences.Set( 7, value ); }
    [Property, Title( "#nlw.ui.44252ca0d945" ), Order( 8 ), Range( 0f, 1f ), Step( 0.05f )]
    public float CockpitLookAhead { get => NLWPreferences.Read( 8 ); set => NLWPreferences.Set( 8, value ); }
}
public sealed class NLWVehicleSettings
{
    [Property, Title( "#nlw.ui.b79a75c0c2d2" ), Range( 60, 140 ), Step( 5 ), Order( 0 )]
    public int Steering { get => (int)NLWPreferences.Read( 9 ); set => NLWPreferences.Set( 9, value ); }
    [Property, Title( "#nlw.ui.616f45d77989" ), Range( 70, 120 ), Step( 5 ), Order( 1 )]
        [Description( "#nlw.ui.9bdf903b7e8a" )]
    public int SpeedLock { get => (int)NLWPreferences.Read( 10 ); set => NLWPreferences.Set( 10, value ); }
    [Property, Title( "#nlw.ui.c28ce74342fd" ), Range( 50, 150 ), Step( 5 ), Order( 2 )]
    public int Throttle { get => (int)NLWPreferences.Read( 11 ); set => NLWPreferences.Set( 11, value ); }
    [Property, Title( "#nlw.ui.892efe9f5f8b" ), Range( 0, 100 ), Step( 5 ), Order( 3 )]
        [Description( "#nlw.ui.a346a9da3818" )]
    public int Drift { get => (int)NLWPreferences.Read( 12 ); set => NLWPreferences.Set( 12, value ); }
    [Property, Title("#nlw.ui.f22b32f171bd"), Order(4)]
    [Description("#nlw.ui.2184b83c968b")]
    public bool MilesPerHour { get => NLWPreferences.Miles(); set => NLWPreferences.Set(28,value?1f:0f); }
    [Property, Title("#nlw.ui.53dedae27eb8"), Order(5)]
    [Description("#nlw.ui.4add1e8e25dd")]
    public bool FullWithoutShift { get => NLWPreferences.Read(29)>0f; set => NLWPreferences.Set(29,value?1f:0f); }
    [Property, Title("#nlw.ui.ce697ed46bc7"), Order(6)]
    [Description("#nlw.ui.b02b6088dda7")]
    public bool PreloadTextures { get => NLWPreferences.PreloadTextures(); set => NLWPreferences.Set(31,value?1f:0f); }
}

public sealed class NLWSpawnSettings
{
    [Property, Title("#nlw.ui.1ec64337ad9b"), Order(0)]
    [Description("#nlw.ui.682e4d13a99d")]
    public bool RestrictAggressor { get => NLWPreferences.Read(30)>0f; set => NLWPreferences.Set(30,value?1f:0f); }
}

public sealed class NLWImpactSettings
{
    [Property, Title("#nlw.ui.be8be3a29f83"), Order(0)]
    public bool BodyDeformation { get => NLWPreferences.Read(13)>0f; set => NLWPreferences.Set(13,value?1f:0f); }
    [Property, Title("#nlw.ui.dfc0978bd440"), Order(1)]
    public bool WheelDeformation { get => NLWPreferences.Read(14)>0f; set => NLWPreferences.Set(14,value?1f:0f); }
    [Property, Title("#nlw.ui.9eee1c3d637b"), Order(2)]
    public bool DentShader { get => NLWPreferences.Read(15)>0f; set => NLWPreferences.Set(15,value?1f:0f); }
}
public sealed class NLWAudioSettings
{
    [Property, Title( "#nlw.ui.80b668698330" ), Range( 0, 150 ), Step( 5 ), Order( 0 )]
    public int Master { get => (int)NLWPreferences.Read( 17 ); set => NLWPreferences.Set( 17, value ); }
    [Property, Title( "#nlw.ui.a0481eb04214" ), Range( 0, 150 ), Step( 5 ), Order( 1 )]
    public int Motor { get => (int)NLWPreferences.Read( 18 ); set => NLWPreferences.Set( 18, value ); }
    [Property, Title( "#nlw.ui.d75211033f0b" ), Range( 0, 150 ), Step( 5 ), Order( 2 )]
    public int Rolling { get => (int)NLWPreferences.Read( 19 ); set => NLWPreferences.Set( 19, value ); }
    [Property, Title( "#nlw.ui.2afb2e186873" ), Range( 0, 150 ), Step( 5 ), Order( 3 )]
    public int Surface { get => (int)NLWPreferences.Read( 20 ); set => NLWPreferences.Set( 20, value ); }
    [Property, Title( "#nlw.ui.377206e22cf4" ), Range( 0, 150 ), Step( 5 ), Order( 4 )]
    public int Skid { get => (int)NLWPreferences.Read( 21 ); set => NLWPreferences.Set( 21, value ); }
    [Property, Title( "#nlw.ui.cec21d034a99" ), Range( 0, 150 ), Step( 5 ), Order( 5 )]
    public int Suspension { get => (int)NLWPreferences.Read( 22 ); set => NLWPreferences.Set( 22, value ); }
    [Property, Title( "#nlw.ui.5d584014120f" ), Range( 0, 150 ), Step( 5 ), Order( 6 )]
    public int Blower { get => (int)NLWPreferences.Read( 23 ); set => NLWPreferences.Set( 23, value ); }
    [Property, Title( "#nlw.ui.be896dccea93" ), Range( 0, 150 ), Step( 5 ), Order( 7 )]
    public int Turbo { get => (int)NLWPreferences.Read( 24 ); set => NLWPreferences.Set( 24, value ); }
    [Property, Title( "#nlw.ui.1f2d8b33b12b" ), Range( 0, 150 ), Step( 5 ), Order( 8 )]
    public int Nitro { get => (int)NLWPreferences.Read( 25 ); set => NLWPreferences.Set( 25, value ); }
    [Property, Title( "#nlw.ui.cb24ea4831d7" ), Range( 0, 150 ), Step( 5 ), Order( 9 )]
    public int Signals { get => (int)NLWPreferences.Read( 26 ); set => NLWPreferences.Set( 26, value ); }
    [Property, Title( "#nlw.ui.25dc2971dd07" ), Range( 0, 150 ), Step( 5 ), Order( 10 )]
    public int Impact { get => (int)NLWPreferences.Read( 27 ); set => NLWPreferences.Set( 27, value ); }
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
		if(car.TankExploded || car.IntakeUnderwater)return null;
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
