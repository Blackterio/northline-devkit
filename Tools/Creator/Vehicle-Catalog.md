# Northline vehicle catalog

Choose from 169 starting vehicles by Sandbox category. Click a name to open the prefab or a base key to open its spawn registration (`.sent`). The host-restricted Aggressor is excluded.

Copy the key into [Vehicle.cjs](Vehicle.cjs), for example `base: 'aster_64'`. Adjust the example configuration to match the chosen vehicle. See [Fitting your own car](Vehicle-Setup.md) or [Building other vehicle types](Other-Vehicles.md).

The kit includes stock registrations and prefabs under `Assets/`. The Northline Vehicles Workshop add-on supplies their models, sounds and icons at runtime. Use your own icon and keep custom assets in your own namespace.

**Kind** is the shared `NLWDrive.Kind` setting. Match it before adapting a vehicle. Keep specialized components and their object references together. Changing the menu category alone cannot change the physics.

**Seats** includes the driver. **Gears** counts forward ratios. **Kits** counts configured service kit groups. A dash means the prefab omits that field.

[Cars/Compact (4)](#compact) · [Cars/Coupe (6)](#coupe) · [Cars/Sedan (24)](#sedan) · [Cars/Wagon (3)](#wagon) · [Cars/Muscle (17)](#muscle) · [Cars/Sport (18)](#sport) · [Cars/Super (10)](#super) · [Cars/SUV (26)](#suv) · [Cars/Off-Road (9)](#off-road) · [Cars/Pickup (12)](#pickup) · [Cars/Van (5)](#van) · [Cars/Truck (3)](#truck) · [Cars/Bikes (4)](#bikes) · [Cars/ATV (3)](#atv) · [Cars/Special (4)](#special) · [Helicopters (13)](#helicopters) · [Planes (3)](#planes) · [Air (2)](#air) · [Water (1)](#water) · [Trailers (2)](#trailers)

## Compact

Match the short wheelbase and steering lock. Check front tire clearance at full steering and full suspension travel.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Annis Kawaii](../../Assets/vehicles/nlw/annis_kawaii.prefab) | [`annis_kawaii`](../../Assets/registrations/nlw/annis_kawaii.sent) | Road | 2 | 5 | 8 |
| [Benefactor Panto Citi](../../Assets/vehicles/nlw/benefactor_panto_citi.prefab) | [`benefactor_panto_citi`](../../Assets/registrations/nlw/benefactor_panto_citi.sent) | Road | 2 | 6 | 0 |
| [Dinka Citi](../../Assets/vehicles/nlw/dinka_citi.prefab) | [`dinka_citi`](../../Assets/registrations/nlw/dinka_citi.sent) | Road | 4 | 5 | 8 |
| [Grotti Piccolo](../../Assets/vehicles/nlw/grotti_piccolo.prefab) | [`grotti_piccolo`](../../Assets/registrations/nlw/grotti_piccolo.sent) | Road | 2 | 4 | 1 |

## Coupe

Fit the front seats to the door openings. Check the passenger exits and the view through the roof pillars.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Albany Manana](../../Assets/vehicles/nlw/albany_manana.prefab) | [`albany_manana`](../../Assets/registrations/nlw/albany_manana.sent) | Road | 2 | 4 | 0 |
| [Dinka Kanjo SJ](../../Assets/vehicles/nlw/dinka_kanjo_sj_custom.prefab) | [`dinka_kanjo_sj_custom`](../../Assets/registrations/nlw/dinka_kanjo_sj_custom.sent) | Road | 4 | 5 | 7 |
| [Lampadati Felon](../../Assets/vehicles/nlw/lampadati_felon.prefab) | [`lampadati_felon`](../../Assets/registrations/nlw/lampadati_felon.sent) | Road | 4 | 6 | 7 |
| [Ocelot Jackal](../../Assets/vehicles/nlw/ocelot_jackal.prefab) | [`ocelot_jackal`](../../Assets/registrations/nlw/ocelot_jackal.sent) | Road | 4 | 6 | 7 |
| [Übermacht Oracle](../../Assets/vehicles/nlw/ubermacht_oracle.prefab) | [`ubermacht_oracle`](../../Assets/registrations/nlw/ubermacht_oracle.sent) | Road | 5 | 5 | 2 |
| [Übermacht Oracle XS](../../Assets/vehicles/nlw/ubermacht_oracle_xs.prefab) | [`ubermacht_oracle_xs`](../../Assets/registrations/nlw/ubermacht_oracle_xs.sent) | Road | 5 | 5 | 1 |

## Sedan

Align the front and rear rows independently. Test every exit beside a wall and check the rear camera.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Albany Emperor](../../Assets/vehicles/nlw/albany_emperor.prefab) | [`albany_emperor`](../../Assets/registrations/nlw/albany_emperor.sent) | Road | 5 | 4 | 1 |
| [Albany Esperanto](../../Assets/vehicles/nlw/albany_esperanto.prefab) | [`albany_esperanto`](../../Assets/registrations/nlw/albany_esperanto.sent) | Road | 4 | 5 | 6 |
| [Albany Primo](../../Assets/vehicles/nlw/albany_primo.prefab) | [`albany_primo`](../../Assets/registrations/nlw/albany_primo.sent) | Road | 4 | 5 | 7 |
| [Albany Stretch](../../Assets/vehicles/nlw/albany_stretch.prefab) | [`albany_stretch`](../../Assets/registrations/nlw/albany_stretch.sent) | Road | 5 | 5 | 1 |
| [Albany Washington](../../Assets/vehicles/nlw/albany_washington.prefab) | [`albany_washington`](../../Assets/registrations/nlw/albany_washington.sent) | Road | 5 | 5 | 1 |
| [Benefactor Glendale](../../Assets/vehicles/nlw/benefactor_glendale.prefab) | [`benefactor_glendale`](../../Assets/registrations/nlw/benefactor_glendale.sent) | Road | 4 | 5 | 5 |
| [Benefactor Schafter](../../Assets/vehicles/nlw/benefactor_schafter.prefab) | [`benefactor_schafter`](../../Assets/registrations/nlw/benefactor_schafter.sent) | Road | 5 | 5 | 9 |
| [Cheval Fugitive](../../Assets/vehicles/nlw/cheval_fugitive.prefab) | [`cheval_fugitive`](../../Assets/registrations/nlw/cheval_fugitive.sent) | Road | 5 | 6 | 1 |
| [Declasse Asea](../../Assets/vehicles/nlw/declasse_asea.prefab) | [`declasse_asea`](../../Assets/registrations/nlw/declasse_asea.sent) | Road | 4 | 5 | 8 |
| [Declasse Premier](../../Assets/vehicles/nlw/declasse_premier.prefab) | [`declasse_premier`](../../Assets/registrations/nlw/declasse_premier.sent) | Road | 4 | 5 | 5 |
| [Dundreary Admiral](../../Assets/vehicles/nlw/dundreary_admiral.prefab) | [`dundreary_admiral`](../../Assets/registrations/nlw/dundreary_admiral.sent) | Road | 4 | 5 | 2 |
| [Enus Super Diamond](../../Assets/vehicles/nlw/enus_super_diamond.prefab) | [`enus_super_diamond`](../../Assets/registrations/nlw/enus_super_diamond.sent) | Road | 5 | 5 | 1 |
| [Karin Asterope](../../Assets/vehicles/nlw/karin_asterope.prefab) | [`karin_asterope`](../../Assets/registrations/nlw/karin_asterope.sent) | Road | 4 | 5 | 1 |
| [Karin Intruder](../../Assets/vehicles/nlw/karin_intruder.prefab) | [`karin_intruder`](../../Assets/registrations/nlw/karin_intruder.sent) | Road | 4 | 5 | 5 |
| [Northline Karin Kuruma](../../Assets/vehicles/nlw/nlw_kuruma.prefab) | [`nlw_kuruma`](../../Assets/registrations/nlw/nlw_kuruma.sent) | Road | 4 | 5 | 5 |
| [Northline RUNE Cheburek](../../Assets/vehicles/nlw/nlw_rune_cheburek.prefab) | [`nlw_rune_cheburek`](../../Assets/registrations/nlw/nlw_rune_cheburek.sent) | Road | 4 | 5 | 11 |
| [Obey Tailgater](../../Assets/vehicles/nlw/obey_tailgater.prefab) | [`obey_tailgater`](../../Assets/registrations/nlw/obey_tailgater.sent) | Road | 5 | 5 | 11 |
| [Übermacht Sentinel XS4 Custom](../../Assets/vehicles/nlw/ubermacht_sentinel_xs4_custom.prefab) | [`ubermacht_sentinel_xs4_custom`](../../Assets/registrations/nlw/ubermacht_sentinel_xs4_custom.sent) | Road | 4 | 6 | 1 |
| [Vapid Cruiser](../../Assets/vehicles/nlw/vapid_cruiser.prefab) | [`vapid_cruiser`](../../Assets/registrations/nlw/vapid_cruiser.sent) | Road | 5 | 5 | 2 |
| [Vapid Interceptor](../../Assets/vehicles/nlw/vapid_interceptor.prefab) | [`vapid_interceptor`](../../Assets/registrations/nlw/vapid_interceptor.sent) | Road | 5 | 5 | 7 |
| [Vapid Police Cruiser](../../Assets/vehicles/nlw/vapid_police_cruiser.prefab) | [`vapid_police_cruiser`](../../Assets/registrations/nlw/vapid_police_cruiser.sent) | Road | 5 | 5 | 3 |
| [Vapid Police Interceptor](../../Assets/vehicles/nlw/vapid_police_interceptor.prefab) | [`vapid_police_interceptor`](../../Assets/registrations/nlw/vapid_police_interceptor.sent) | Road | 5 | 5 | 9 |
| [Vapid Stanier](../../Assets/vehicles/nlw/vapid_stanier_new.prefab) | [`vapid_stanier_new`](../../Assets/registrations/nlw/vapid_stanier_new.sent) | Road | 4 | 5 | 1 |
| [Vulcar Warrener](../../Assets/vehicles/nlw/vulcar_warrener.prefab) | [`vulcar_warrener`](../../Assets/registrations/nlw/vulcar_warrener.sent) | Road | 4 | 5 | 9 |

## Wagon

Keep the cargo area inside the collision hulls. Check the longer rear overhang on ramps.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Dundreary Regina](../../Assets/vehicles/nlw/dundreary_regina.prefab) | [`dundreary_regina`](../../Assets/registrations/nlw/dundreary_regina.sent) | Road | 5 | 5 | 2 |
| [Vulcar Ingot](../../Assets/vehicles/nlw/vulcar_ingot.prefab) | [`vulcar_ingot`](../../Assets/registrations/nlw/vulcar_ingot.sent) | Road | 5 | 5 | 3 |
| [Zirconium Stratum](../../Assets/vehicles/nlw/zirconium_stratum.prefab) | [`zirconium_stratum`](../../Assets/registrations/nlw/zirconium_stratum.sent) | Road | 5 | 5 | 6 |

## Muscle

Start with Northline Aster 64 for a four-seat car. Match the rear tire radius and axle positions before adjusting torque or gearing.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Bravado Buffalo SX](../../Assets/vehicles/nlw/bravado_buffalo_sx.prefab) | [`bravado_buffalo_sx`](../../Assets/registrations/nlw/bravado_buffalo_sx.sent) | Road | 4 | 8 | 2 |
| [Bravado Gauntlet Classic](../../Assets/vehicles/nlw/bravado_gauntlet_classic_1.prefab) | [`bravado_gauntlet_classic_1`](../../Assets/registrations/nlw/bravado_gauntlet_classic_1.sent) | Road | 4 | 4 | 10 |
| [Bravado Gauntlet Facelift](../../Assets/vehicles/nlw/bravado_gauntlet_facelift.prefab) | [`bravado_gauntlet_facelift`](../../Assets/registrations/nlw/bravado_gauntlet_facelift.sent) | Road | 4 | 8 | 2 |
| [Bravado Greenwood FD](../../Assets/vehicles/nlw/bravado_greenwood_fd.prefab) | [`bravado_greenwood_fd`](../../Assets/registrations/nlw/bravado_greenwood_fd.sent) | Road | 4 | 3 | 3 |
| [Bravado Vulture](../../Assets/vehicles/nlw/bravado_vulture.prefab) | [`bravado_vulture`](../../Assets/registrations/nlw/bravado_vulture.sent) | Road | 4 | 5 | 12 |
| [Classique Stallion Remake](../../Assets/vehicles/nlw/classique_stallion_remake.prefab) | [`classique_stallion_remake`](../../Assets/registrations/nlw/classique_stallion_remake.sent) | Road | 4 | 4 | 12 |
| [Declasse Impaler LX](../../Assets/vehicles/nlw/impaler_lx.prefab) | [`impaler_lx`](../../Assets/registrations/nlw/impaler_lx.sent) | Road | 5 | 4 | 0 |
| [Declasse Vigero Bandit](../../Assets/vehicles/nlw/declasse_vigero_bandit.prefab) | [`declasse_vigero_bandit`](../../Assets/registrations/nlw/declasse_vigero_bandit.sent) | Road | 2 | 5 | 10 |
| [Declasse Vigero Rumbler](../../Assets/vehicles/nlw/declasse_vigero_rumbler.prefab) | [`declasse_vigero_rumbler`](../../Assets/registrations/nlw/declasse_vigero_rumbler.sent) | Road | 4 | 5 | 14 |
| [Dukes Base Vehicle](../../Assets/vehicles/nlw/dukes.prefab) | [`dukes`](../../Assets/registrations/nlw/dukes.sent) | Road | 2 | 4 | 9 |
| [Dukes Jalopy](../../Assets/vehicles/nlw/dukes_jalopy.prefab) | [`dukes_jalopy`](../../Assets/registrations/nlw/dukes_jalopy.sent) | Road | 2 | 4 | 1 |
| [Hellenbach 450 S.S.C](../../Assets/vehicles/nlw/hellenbach_450_ssc_1.prefab) | [`hellenbach_450_ssc_1`](../../Assets/registrations/nlw/hellenbach_450_ssc_1.sent) | Road | 4 | 5 | 12 |
| [Hellenbach 450 S.S.C Police](../../Assets/vehicles/nlw/hellenbach_450_ssc_police.prefab) | [`hellenbach_450_ssc_police`](../../Assets/registrations/nlw/hellenbach_450_ssc_police.sent) | Road | 4 | 5 | 0 |
| [Northline Aster 64](../../Assets/vehicles/nlw/aster_64.prefab) | [`aster_64`](../../Assets/registrations/nlw/aster_64.sent) | Road | 4 | 5 | 0 |
| [Vapid Dominator 645](../../Assets/vehicles/nlw/vapid_dominator_645.prefab) | [`vapid_dominator_645`](../../Assets/registrations/nlw/vapid_dominator_645.sent) | Road | 4 | 5 | 14 |
| [Vapid Dominator 645 Soft Roof](../../Assets/vehicles/nlw/vapid_dominator_645_1.prefab) | [`vapid_dominator_645_1`](../../Assets/registrations/nlw/vapid_dominator_645_1.sent) | Road | 4 | 5 | 14 |
| [Vapid Dominator GTC](../../Assets/vehicles/nlw/vapid_dominator_gtc.prefab) | [`vapid_dominator_gtc`](../../Assets/registrations/nlw/vapid_dominator_gtc.sent) | Road | 2 | 5 | 3 |

## Sport

Check ground clearance and cornering under braking. Hovercar entries also need their lift controls and moving wheel assemblies.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Annis Elegy](../../Assets/vehicles/nlw/annis_elegy.prefab) | [`annis_elegy`](../../Assets/registrations/nlw/annis_elegy.sent) | Road | 2 | 5 | 10 |
| [Annis Elegy RH-7](../../Assets/vehicles/nlw/annis_elegy_rh_7.prefab) | [`annis_elegy_rh_7`](../../Assets/registrations/nlw/annis_elegy_rh_7.sent) | Road | 2 | 6 | 9 |
| [Annis Elegy RH6](../../Assets/vehicles/nlw/annis_elegy_rh6.prefab) | [`annis_elegy_rh6`](../../Assets/registrations/nlw/annis_elegy_rh6.sent) | Road | 2 | 5 | 9 |
| [Annis Euros](../../Assets/vehicles/nlw/annis_euros_custom.prefab) | [`annis_euros_custom`](../../Assets/registrations/nlw/annis_euros_custom.sent) | Road | 2 | 7 | 10 |
| [Annis Requiem ZR](../../Assets/vehicles/nlw/annis_requiem_zr.prefab) | [`annis_requiem_zr`](../../Assets/registrations/nlw/annis_requiem_zr.sent) | Road | 2 | 5 | 8 |
| [Annis Roxanne](../../Assets/vehicles/nlw/annis_roxanne.prefab) | [`annis_roxanne`](../../Assets/registrations/nlw/annis_roxanne.sent) | Road | 2 | 6 | 6 |
| [Annis ZR-350](../../Assets/vehicles/nlw/annis_zr350.prefab) | [`annis_zr350`](../../Assets/registrations/nlw/annis_zr350.sent) | Road | 2 | 5 | 8 |
| [Bravado Banshee Alien](../../Assets/vehicles/nlw/bravado_banshee_alien_styling.prefab) | [`bravado_banshee_alien_styling`](../../Assets/registrations/nlw/bravado_banshee_alien_styling.sent) | Road | 2 | 6 | 6 |
| [Bravado Buffalo (USMS)](../../Assets/vehicles/nlw/bravado_buffalo_usms.prefab) | [`bravado_buffalo_usms`](../../Assets/registrations/nlw/bravado_buffalo_usms.sent) | Road | 4 | 5 | 4 |
| [Dinka Jester](../../Assets/vehicles/nlw/dinka_jester.prefab) | [`dinka_jester`](../../Assets/registrations/nlw/dinka_jester.sent) | Road | 2 | 6 | 8 |
| [Invetero Coquette D5 SMC](../../Assets/vehicles/nlw/invetero_coquette_d5_smc.prefab) | [`invetero_coquette_d5_smc`](../../Assets/registrations/nlw/invetero_coquette_d5_smc.sent) | Road | 2 | 6 | 10 |
| [Karin Sultan RSV8 Mk2](../../Assets/vehicles/nlw/karin_sultan_rsv8_mk2.prefab) | [`karin_sultan_rsv8_mk2`](../../Assets/registrations/nlw/karin_sultan_rsv8_mk2.sent) | Road | 2 | 5 | 12 |
| [Maibatsu Penumbra Retro](../../Assets/vehicles/nlw/maibatsu_penumbra_retro.prefab) | [`maibatsu_penumbra_retro`](../../Assets/registrations/nlw/maibatsu_penumbra_retro.sent) | Road | 2 | 5 | 13 |
| [Maibatsu Sunrise R](../../Assets/vehicles/nlw/maibatsu_sunrise_r.prefab) | [`maibatsu_sunrise_r`](../../Assets/registrations/nlw/maibatsu_sunrise_r.sent) | Road | 4 | 5 | 11 |
| [Northline Deluxo Time Machine](../../Assets/vehicles/nlw/nlw_deluxo_time.prefab) | [`nlw_deluxo_time`](../../Assets/registrations/nlw/nlw_deluxo_time.sent) | Hovercar | 2 | 5 | 1 |
| [Northline Imponte Deluxo](../../Assets/vehicles/nlw/nlw_deluxo.prefab) | [`nlw_deluxo`](../../Assets/registrations/nlw/nlw_deluxo.sent) | Hovercar | 2 | 5 | 1 |
| [Northline Invetero Coquette](../../Assets/vehicles/nlw/nlw_coquette.prefab) | [`nlw_coquette`](../../Assets/registrations/nlw/nlw_coquette.sent) | Road | 2 | 5 | 9 |
| [Northline Karin Futo](../../Assets/vehicles/nlw/nlw_futo.prefab) | [`nlw_futo`](../../Assets/registrations/nlw/nlw_futo.sent) | Road | 2 | 5 | 9 |

## Super

Check high-speed steering and suspension travel. Keep the Rocket propulsion settings and effects together when adapting a boost vehicle.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Coil Rocket Voltic](../../Assets/vehicles/nlw/nlw_voltic2.prefab) | [`nlw_voltic2`](../../Assets/registrations/nlw/nlw_voltic2.sent) | Rocket | 2 | 5 | 0 |
| [Northline Coil Voltic](../../Assets/vehicles/nlw/nlw_voltic.prefab) | [`nlw_voltic`](../../Assets/registrations/nlw/nlw_voltic.sent) | Road | 2 | 5 | 7 |
| [Northline Grotti Turismo R](../../Assets/vehicles/nlw/nlw_turismor.prefab) | [`nlw_turismor`](../../Assets/registrations/nlw/nlw_turismor.sent) | Road | 2 | 5 | 7 |
| [Northline Överflöd Entity XF](../../Assets/vehicles/nlw/nlw_entityxf.prefab) | [`nlw_entityxf`](../../Assets/registrations/nlw/nlw_entityxf.sent) | Road | 2 | 5 | 7 |
| [Northline Pegassi Vacca](../../Assets/vehicles/nlw/nlw_vacca.prefab) | [`nlw_vacca`](../../Assets/registrations/nlw/nlw_vacca.sent) | Road | 2 | 5 | 5 |
| [Northline Pegassi Zentorno](../../Assets/vehicles/nlw/nlw_zentorno.prefab) | [`nlw_zentorno`](../../Assets/registrations/nlw/nlw_zentorno.sent) | Road | 2 | 5 | 11 |
| [Northline Progen Itali GTB](../../Assets/vehicles/nlw/nlw_italigtb.prefab) | [`nlw_italigtb`](../../Assets/registrations/nlw/nlw_italigtb.sent) | Road | 2 | 5 | 8 |
| [Northline Vapid Bullet](../../Assets/vehicles/nlw/nlw_bullet.prefab) | [`nlw_bullet`](../../Assets/registrations/nlw/nlw_bullet.sent) | Road | 2 | 5 | 0 |
| [Pegassi Infernus](../../Assets/vehicles/nlw/pegassi_infernus.prefab) | [`pegassi_infernus`](../../Assets/registrations/nlw/pegassi_infernus.sent) | Road | 2 | 6 | 3 |
| [Progen Tyrus S](../../Assets/vehicles/nlw/progen_tyrus_s_custom.prefab) | [`progen_tyrus_s_custom`](../../Assets/registrations/nlw/progen_tyrus_s_custom.sent) | Road | 2 | 6 | 10 |

## SUV

Match ride height, track width and center of mass. Test stability on side slopes and clearance for the rear seats.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Albany Cavalcade](../../Assets/vehicles/nlw/albany_cavalcade.prefab) | [`albany_cavalcade`](../../Assets/registrations/nlw/albany_cavalcade.sent) | Road | 5 | 4 | 6 |
| [Albany Cavalcade II](../../Assets/vehicles/nlw/albany_cavalcade_2.prefab) | [`albany_cavalcade_2`](../../Assets/registrations/nlw/albany_cavalcade_2.sent) | Road | 5 | 4 | 1 |
| [Benefactor Dubsta](../../Assets/vehicles/nlw/benefactor_dubsta.prefab) | [`benefactor_dubsta`](../../Assets/registrations/nlw/benefactor_dubsta.sent) | Road | 5 | 5 | 10 |
| [Benefactor Dubsta (Custom)](../../Assets/vehicles/nlw/benefactor_dubsta2.prefab) | [`benefactor_dubsta2`](../../Assets/registrations/nlw/benefactor_dubsta2.sent) | Road | 5 | 5 | 7 |
| [Benefactor Serrano](../../Assets/vehicles/nlw/benefactor_serrano.prefab) | [`benefactor_serrano`](../../Assets/registrations/nlw/benefactor_serrano.sent) | Road | 4 | 6 | 7 |
| [Bravado Gresley](../../Assets/vehicles/nlw/bravado_gresley.prefab) | [`bravado_gresley`](../../Assets/registrations/nlw/bravado_gresley.sent) | Road | 5 | 6 | 6 |
| [Canis Mesa](../../Assets/vehicles/nlw/canis_mesa.prefab) | [`canis_mesa`](../../Assets/registrations/nlw/canis_mesa.sent) | Road | 4 | 5 | 3 |
| [Canis Seminole](../../Assets/vehicles/nlw/canis_seminole.prefab) | [`canis_seminole`](../../Assets/registrations/nlw/canis_seminole.sent) | Road | 5 | 5 | 1 |
| [Declasse Alamo](../../Assets/vehicles/nlw/declasse_alamo.prefab) | [`declasse_alamo`](../../Assets/registrations/nlw/declasse_alamo.sent) | Road | 5 | 5 | 1 |
| [Declasse Granger](../../Assets/vehicles/nlw/declasse_granger.prefab) | [`declasse_granger`](../../Assets/registrations/nlw/declasse_granger.sent) | Road | 4 | 5 | 2 |
| [Declasse Granger 3600LX](../../Assets/vehicles/nlw/declasse_granger_3600lx_usss.prefab) | [`declasse_granger_3600lx_usss`](../../Assets/registrations/nlw/declasse_granger_3600lx_usss.sent) | Road | 5 | 4 | 3 |
| [Declasse Rancher XL](../../Assets/vehicles/nlw/declasse_rancher_xl.prefab) | [`declasse_rancher_xl`](../../Assets/registrations/nlw/declasse_rancher_xl.sent) | Road | 5 | 5 | 1 |
| [Dundreary Landstalker](../../Assets/vehicles/nlw/dundreary_landstalker.prefab) | [`dundreary_landstalker`](../../Assets/registrations/nlw/dundreary_landstalker.sent) | Road | 5 | 5 | 5 |
| [Emperor Habanero](../../Assets/vehicles/nlw/emperor_habanero.prefab) | [`emperor_habanero`](../../Assets/registrations/nlw/emperor_habanero.sent) | Road | 5 | 5 | 1 |
| [Enus Huntley S](../../Assets/vehicles/nlw/enus_huntley_s.prefab) | [`enus_huntley_s`](../../Assets/registrations/nlw/enus_huntley_s.sent) | Road | 4 | 6 | 4 |
| [Fathom FQ 2](../../Assets/vehicles/nlw/fathom_fq_2.prefab) | [`fathom_fq_2`](../../Assets/registrations/nlw/fathom_fq_2.sent) | Road | 4 | 5 | 1 |
| [Gallivanter Baller](../../Assets/vehicles/nlw/gallivanter_baller.prefab) | [`gallivanter_baller`](../../Assets/registrations/nlw/gallivanter_baller.sent) | Road | 5 | 5 | 5 |
| [Gallivanter Baller II](../../Assets/vehicles/nlw/gallivanter_baller_2.prefab) | [`gallivanter_baller_2`](../../Assets/registrations/nlw/gallivanter_baller_2.sent) | Road | 5 | 5 | 1 |
| [Gallivanter Peacemaker](../../Assets/vehicles/nlw/gallivanter_peacemaker_3.prefab) | [`gallivanter_peacemaker_3`](../../Assets/registrations/nlw/gallivanter_peacemaker_3.sent) | Road | 4 | 5 | 10 |
| [Karin BeeJay XL](../../Assets/vehicles/nlw/karin_beejay_xl.prefab) | [`karin_beejay_xl`](../../Assets/registrations/nlw/karin_beejay_xl.sent) | Road | 4 | 5 | 6 |
| [Karin Borneo](../../Assets/vehicles/nlw/karin_borneo_2.prefab) | [`karin_borneo_2`](../../Assets/registrations/nlw/karin_borneo_2.sent) | Road | 5 | 6 | 10 |
| [Karin Borneo I](../../Assets/vehicles/nlw/karin_borneo_1.prefab) | [`karin_borneo_1`](../../Assets/registrations/nlw/karin_borneo_1.sent) | Road | 5 | 5 | 10 |
| [Mammoth Patriot](../../Assets/vehicles/nlw/mammoth_patriot.prefab) | [`mammoth_patriot`](../../Assets/registrations/nlw/mammoth_patriot.sent) | Road | 5 | 5 | 5 |
| [Obey Rocoto](../../Assets/vehicles/nlw/obey_rocoto.prefab) | [`obey_rocoto`](../../Assets/registrations/nlw/obey_rocoto.sent) | Road | 5 | 5 | 1 |
| [Vapid Radius](../../Assets/vehicles/nlw/vapid_radius.prefab) | [`vapid_radius`](../../Assets/registrations/nlw/vapid_radius.sent) | Road | 5 | 5 | 1 |
| [Vapid Scout SAHP](../../Assets/vehicles/nlw/vapid_scout_sahp.prefab) | [`vapid_scout_sahp`](../../Assets/registrations/nlw/vapid_scout_sahp.sent) | Road | 5 | 5 | 3 |

## Off-Road

Check tire contact with opposite wheels compressed and extended. Test uphill starts and steep approaches.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [BF Bifta](../../Assets/vehicles/nlw/bf_bifta.prefab) | [`bf_bifta`](../../Assets/registrations/nlw/bf_bifta.sent) | Road | 2 | 5 | 5 |
| [BF Dune Buggy](../../Assets/vehicles/nlw/bf_dune_buggy.prefab) | [`bf_dune_buggy`](../../Assets/registrations/nlw/bf_dune_buggy.sent) | Road | 2 | 5 | 1 |
| [BF Injection](../../Assets/vehicles/nlw/bf_injection.prefab) | [`bf_injection`](../../Assets/registrations/nlw/bf_injection.sent) | Road | 2 | 5 | 2 |
| [Canis Kalahari](../../Assets/vehicles/nlw/canis_kalahari.prefab) | [`canis_kalahari`](../../Assets/registrations/nlw/canis_kalahari.sent) | Road | 2 | 4 | 6 |
| [Canis Mesa Military](../../Assets/vehicles/nlw/canis_mesa_military.prefab) | [`canis_mesa_military`](../../Assets/registrations/nlw/canis_mesa_military.sent) | Road | 4 | 5 | 4 |
| [Cheval Marshall](../../Assets/vehicles/nlw/cheval_marshall.prefab) | [`cheval_marshall`](../../Assets/registrations/nlw/cheval_marshall.sent) | Road | 2 | 3 | 4 |
| [Coil Brawler](../../Assets/vehicles/nlw/coil_brawler.prefab) | [`coil_brawler`](../../Assets/registrations/nlw/coil_brawler.sent) | Road | 2 | 5 | 4 |
| [Declasse Brutus](../../Assets/vehicles/nlw/declasse_brutus.prefab) | [`declasse_brutus`](../../Assets/registrations/nlw/declasse_brutus.sent) | Road | 5 | 8 | 9 |
| [Maibatsu Monstrociti](../../Assets/vehicles/nlw/maibatsu_monstrociti.prefab) | [`maibatsu_monstrociti`](../../Assets/registrations/nlw/maibatsu_monstrociti.sent) | Road | 2 | 5 | 12 |

## Pickup

Fit the cab and bed collision separately. Verify rear axle travel, tail clearance and any tow attachment.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Bravado Bison](../../Assets/vehicles/nlw/bravado_bison.prefab) | [`bravado_bison`](../../Assets/registrations/nlw/bravado_bison.sent) | Road | 5 | 6 | 3 |
| [Bravado Bison (McGill-Olsen)](../../Assets/vehicles/nlw/bravado_bison_2.prefab) | [`bravado_bison_2`](../../Assets/registrations/nlw/bravado_bison_2.sent) | Road | 5 | 5 | 3 |
| [Bravado Duneloader](../../Assets/vehicles/nlw/bravado_duneloader.prefab) | [`bravado_duneloader`](../../Assets/registrations/nlw/bravado_duneloader.sent) | Road | 2 | 4 | 1 |
| [Canis Bodhi](../../Assets/vehicles/nlw/canis_bodhi.prefab) | [`canis_bodhi`](../../Assets/registrations/nlw/canis_bodhi.sent) | Road | 4 | 5 | 15 |
| [Declasse Yosemite 2500](../../Assets/vehicles/nlw/declasse_yosemite_2500.prefab) | [`declasse_yosemite_2500`](../../Assets/registrations/nlw/declasse_yosemite_2500.sent) | Road | 5 | 6 | 1 |
| [Gallivanter Peacemaker Pickup](../../Assets/vehicles/nlw/gallivanter_peacemaker_2.prefab) | [`gallivanter_peacemaker_2`](../../Assets/registrations/nlw/gallivanter_peacemaker_2.sent) | Road | 5 | 5 | 11 |
| [Karin Rebel](../../Assets/vehicles/nlw/karin_rebel.prefab) | [`karin_rebel`](../../Assets/registrations/nlw/karin_rebel.sent) | Road | 2 | 6 | 5 |
| [Vapid Bobcat XL](../../Assets/vehicles/nlw/vapid_bobcat_xl.prefab) | [`vapid_bobcat_xl`](../../Assets/registrations/nlw/vapid_bobcat_xl.sent) | Road | 2 | 5 | 4 |
| [Vapid Contender Utility](../../Assets/vehicles/nlw/vapid_contender_utility.prefab) | [`vapid_contender_utility`](../../Assets/registrations/nlw/vapid_contender_utility.sent) | Road | 2 | 5 | 4 |
| [Vapid Sadler](../../Assets/vehicles/nlw/vapid_sadler.prefab) | [`vapid_sadler`](../../Assets/registrations/nlw/vapid_sadler.sent) | Road | 5 | 5 | 4 |
| [Vapid Sandking SWB](../../Assets/vehicles/nlw/vapid_sandking_swb.prefab) | [`vapid_sandking_swb`](../../Assets/registrations/nlw/vapid_sandking_swb.sent) | Road | 2 | 6 | 9 |
| [Vapid Sandking XL](../../Assets/vehicles/nlw/vapid_sandking_xl.prefab) | [`vapid_sandking_xl`](../../Assets/registrations/nlw/vapid_sandking_xl.sent) | Road | 5 | 6 | 8 |

## Van

Check the tall roof collision and each passenger camera. Leave enough clearance at the side exits.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Albany Romero](../../Assets/vehicles/nlw/albany_romero.prefab) | [`albany_romero`](../../Assets/registrations/nlw/albany_romero.sent) | Road | 2 | 5 | 2 |
| [Bravado Rumpo](../../Assets/vehicles/nlw/bravado_rumpo_usms.prefab) | [`bravado_rumpo_usms`](../../Assets/registrations/nlw/bravado_rumpo_usms.sent) | Road | 2 | 5 | 3 |
| [Northline Police Riot](../../Assets/vehicles/nlw/nlw_riot.prefab) | [`nlw_riot`](../../Assets/registrations/nlw/nlw_riot.sent) | Road | 2 | 6 | 1 |
| [Vapid Speedo](../../Assets/vehicles/nlw/vapid_speedo.prefab) | [`vapid_speedo`](../../Assets/registrations/nlw/vapid_speedo.sent) | Road | 4 | 5 | 5 |
| [Vapid Steed 1500](../../Assets/vehicles/nlw/vapid_1500_steed.prefab) | [`vapid_1500_steed`](../../Assets/registrations/nlw/vapid_1500_steed.sent) | Road | 2 | 5 | 4 |

## Truck

Match the axle layout, mass and steering geometry. Check turning clearance and braking with the intended load.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [JoBuilt Hauler 270](../../Assets/vehicles/nlw/jobuilt_hauler_270.prefab) | [`jobuilt_hauler_270`](../../Assets/registrations/nlw/jobuilt_hauler_270.sent) | Road | 2 | 7 | 7 |
| [Northline Maibatsu Mule](../../Assets/vehicles/nlw/nlw_maibatsu_mule.prefab) | [`nlw_maibatsu_mule`](../../Assets/registrations/nlw/nlw_maibatsu_mule.sent) | Road | 2 | 6 | 2 |
| [Northline MTL Pounder](../../Assets/vehicles/nlw/nlw_mtl_pounder.prefab) | [`nlw_mtl_pounder`](../../Assets/registrations/nlw/nlw_mtl_pounder.sent) | Road | 2 | 6 | 2 |

## Bikes

Retain the Bike steering, lean and balance settings. Align the two wheels, fork and rider pose before road tests.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Bati 801](../../Assets/vehicles/nlw/nlw_r_9.prefab) | [`nlw_r_9`](../../Assets/registrations/nlw/nlw_r_9.sent) | Bike | 1 | 6 | 0 |
| [Northline Sanchez](../../Assets/vehicles/nlw/nlw_trail_450.prefab) | [`nlw_trail_450`](../../Assets/registrations/nlw/nlw_trail_450.sent) | Bike | 1 | 6 | 0 |
| [Northline Wintergreen (Patrol)](../../Assets/vehicles/nlw/nlw_patrol_m_8.prefab) | [`nlw_patrol_m_8`](../../Assets/registrations/nlw/nlw_patrol_m_8.sent) | Bike | 1 | 6 | 0 |
| [Northline Wolfsbane](../../Assets/vehicles/nlw/nlw_cruiser_81.prefab) | [`nlw_cruiser_81`](../../Assets/registrations/nlw/nlw_cruiser_81.sent) | Bike | 1 | 6 | 0 |

## ATV

Use a Quad donor. Check the handlebar reach and rider pose, then test four-wheel contact over bumps.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Nagasaki Blazer](../../Assets/vehicles/nlw/nlw_blazer.prefab) | [`nlw_blazer`](../../Assets/registrations/nlw/nlw_blazer.sent) | Quad | 1 | 5 | 1 |
| [Northline Nagasaki Blazer Custom](../../Assets/vehicles/nlw/nlw_blazer_custom.prefab) | [`nlw_blazer_custom`](../../Assets/registrations/nlw/nlw_blazer_custom.sent) | Quad | 1 | 5 | 2 |
| [Northline Nagasaki Blazer Hot Rod](../../Assets/vehicles/nlw/nlw_blazer_hotrod.prefab) | [`nlw_blazer_hotrod`](../../Assets/registrations/nlw/nlw_blazer_hotrod.sent) | Quad | 1 | 5 | 3 |

## Special

Match the actual controller kind. Check the Fire water outlet or the Tank tracks, turret and cannon separately from driving.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Airport Bus](../../Assets/vehicles/nlw/nlw_terminal.prefab) | [`nlw_terminal`](../../Assets/registrations/nlw/nlw_terminal.sent) | Road | 1 | 6 | 0 |
| [Northline Albany Esperanto Taxi](../../Assets/vehicles/nlw/nlw_esperanto_taxi.prefab) | [`nlw_esperanto_taxi`](../../Assets/registrations/nlw/nlw_esperanto_taxi.sent) | Road | 4 | 5 | 0 |
| [Northline MTL Fire Engine](../../Assets/vehicles/nlw/nlw_rescue_12.prefab) | [`nlw_rescue_12`](../../Assets/registrations/nlw/nlw_rescue_12.sent) | Fire | 1 | 6 | 0 |
| [Northline Rhino](../../Assets/vehicles/nlw/nlw_t_42.prefab) | [`nlw_t_42`](../../Assets/registrations/nlw/nlw_t_42.sent) | Tank | 1 | — | — |

## Helicopters

Keep the Heli flight settings and rotor references. Check rotor pivots, pilot view, hover and landing clearance.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Akula](../../Assets/vehicles/nlw/nlw_h_12.prefab) | [`nlw_h_12`](../../Assets/registrations/nlw/nlw_h_12.sent) | Heli | 4 | — | — |
| [Northline Annihilator](../../Assets/vehicles/nlw/nlw_h_18.prefab) | [`nlw_h_18`](../../Assets/registrations/nlw/nlw_h_18.sent) | Heli | 4 | — | — |
| [Northline Buzzard (Weaponized)](../../Assets/vehicles/nlw/nlw_h_2.prefab) | [`nlw_h_2`](../../Assets/registrations/nlw/nlw_h_2.sent) | Heli | 4 | — | — |
| [Northline Cargobob](../../Assets/vehicles/nlw/nlw_tandem_90.prefab) | [`nlw_tandem_90`](../../Assets/registrations/nlw/nlw_tandem_90.sent) | Heli | 8 | — | — |
| [Northline Frogger](../../Assets/vehicles/nlw/nlw_frogger.prefab) | [`nlw_frogger`](../../Assets/registrations/nlw/nlw_frogger.sent) | Heli | 5 | — | — |
| [Northline Havok](../../Assets/vehicles/nlw/nlw_havok.prefab) | [`nlw_havok`](../../Assets/registrations/nlw/nlw_havok.sent) | Heli | 1 | — | — |
| [Northline Hunter](../../Assets/vehicles/nlw/nlw_h_25.prefab) | [`nlw_h_25`](../../Assets/registrations/nlw/nlw_h_25.sent) | Heli | 2 | — | — |
| [Northline Maverick (Air Unit)](../../Assets/vehicles/nlw/nlw_response_h_5.prefab) | [`nlw_response_h_5`](../../Assets/registrations/nlw/nlw_response_h_5.sent) | Heli | 4 | — | — |
| [Northline Maverick (Patrol)](../../Assets/vehicles/nlw/nlw_patrol_h_4.prefab) | [`nlw_patrol_h_4`](../../Assets/registrations/nlw/nlw_patrol_h_4.sent) | Heli | 5 | — | — |
| [Northline Savage](../../Assets/vehicles/nlw/nlw_h_33.prefab) | [`nlw_h_33`](../../Assets/registrations/nlw/nlw_h_33.sent) | Heli | 4 | — | — |
| [Northline Skylift (No magnet)](../../Assets/vehicles/nlw/nlw_lift_70.prefab) | [`nlw_lift_70`](../../Assets/registrations/nlw/nlw_lift_70.sent) | Heli | 3 | — | — |
| [Northline Swift](../../Assets/vehicles/nlw/nlw_executive.prefab) | [`nlw_executive`](../../Assets/registrations/nlw/nlw_executive.sent) | Heli | 4 | — | — |
| [Northline Valkyrie](../../Assets/vehicles/nlw/nlw_h_16.prefab) | [`nlw_h_16`](../../Assets/registrations/nlw/nlw_h_16.sent) | Heli | 4 | — | — |

## Planes

Match the Plane flight settings to the airframe. Test taxiing, lift, control surfaces and landing gear clearance.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline B-11 Strikeforce](../../Assets/vehicles/nlw/nlw_a_15.prefab) | [`nlw_a_15`](../../Assets/registrations/nlw/nlw_a_15.sent) | Plane | 1 | — | — |
| [Northline Mallard](../../Assets/vehicles/nlw/nlw_s_3.prefab) | [`nlw_s_3`](../../Assets/registrations/nlw/nlw_s_3.sent) | Plane | 1 | — | — |
| [Northline P-996 LAZER](../../Assets/vehicles/nlw/nlw_f_20.prefab) | [`nlw_f_20`](../../Assets/registrations/nlw/nlw_f_20.sent) | Plane | 1 | — | — |

## Air

Choose the exact kind first. Airship and Pack use different rider layouts, lift controls and visual parts.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Blimp (Air Services)](../../Assets/vehicles/nlw/nlw_aurora.prefab) | [`nlw_aurora`](../../Assets/registrations/nlw/nlw_aurora.sent) | Airship | 1 | — | — |
| [Northline Thruster](../../Assets/vehicles/nlw/nlw_vector.prefab) | [`nlw_vector`](../../Assets/registrations/nlw/nlw_vector.sent) | Pack | 1 | — | — |

## Water

Use the Water setup. Match the waterline and rider height, then check flotation, steering and dismounts in deep water.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Seashark](../../Assets/vehicles/nlw/nlw_wave_2.prefab) | [`nlw_wave_2`](../../Assets/registrations/nlw/nlw_wave_2.sent) | Water | 1 | — | — |

## Trailers

Keep the Trailer hitch and axle geometry. Test coupling, reversing and uncoupling. A trailer has no driver seat.

| Vehicle prefab | Base key | Kind | Seats | Gears | Kits |
| --- | --- | --- | ---: | ---: | ---: |
| [Northline Flat Trailer](../../Assets/vehicles/nlw/nlw_deck.prefab) | [`nlw_deck`](../../Assets/registrations/nlw/nlw_deck.sent) | Trailer | 0 | — | — |
| [Northline Small Trailer](../../Assets/vehicles/nlw/nlw_utility.prefab) | [`nlw_utility`](../../Assets/registrations/nlw/nlw_utility.sent) | Trailer | 0 | — | — |
