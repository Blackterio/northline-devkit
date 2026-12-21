// Northline Aster 64 Touring. This file runs at build time, outside the game.
// Run: node Tools/Creator/Build.cjs Tools/Creator/Vehicle.cjs ../aster-touring
module.exports = {
  base: 'aster_64',                 // Stock registration ID, without .sent
  author: 'studio',                 // Use your own namespace before releasing
  id: 'aster64',                    // Keep both IDs stable across updates
  title: 'Northline Aster 64 Touring',
  description: 'A four-seat grand tourer with a taller final gear and a 72 litre tank.',
  icon: 'Example.png',              // Relative to this file

  configure({ base, component, setMass }) {
    // Keep a newly selected base intact until you fit its own parts.
    if (base !== 'aster_64') return;
    const drive = component('NLWDrive');
    const engine = drive.Handling;

    setMass(1350);                  // kg, including spring and damping adjustment
    drive.EngineTorqueScale = 1.08;
    drive.TireGripScale = 1.04;
    drive.MaxSteerAngle = 40;       // degrees
    engine.TankCapacity = 72;       // litres
    engine.RearDriveBias = 1;       // 0 front, 0.5 all wheels, 1 rear
    engine.FinalDrive = 3.069;
    engine.ForwardRatios = [3.48, 2.05, 1.37, 1, 0.76];

    // RGB + opacity in 0..1. Pure white selects a random factory finish.
    component('NLWAppearance').FactoryPaint = '0.156863,0.407843,0.509804,1';
  }
};
