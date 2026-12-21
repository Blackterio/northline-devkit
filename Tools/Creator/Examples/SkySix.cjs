'use strict';
// A six-wheel road truck with lift jets and two forward guns.
// Use this example with the Northline Vehicles update that supports HoverEnabled.
module.exports={
  base:'nlw_mtl_pounder',
  author:'studio', id:'skysix',
  title:'Northline Sky Six',
  description:'Three axles, two lift jets and twin fixed guns. Hold H to fly.',
  icon:'../Example.png',
  // assets:'Assets',  // Uncomment with the local models below.
  configure({drive,thirdAxle,hover,fixedGuns,setBody,setWheel,component}){
    thirdAxle(57);
    hover({speed:1320, jets:[[-362,43,13],[-362,-43,13]], fold:false});
    fixedGuns([[198,42,18],[198,-42,18]],24);
    drive.EngineTorqueScale=1.12;
    component('NLWAppearance').FactoryPaint='0.12,0.28,0.33,1';

    // Optional original artwork under Assets/models/nlw_addons/studio/skysix/
    // setBody('body.vmdl');
    // ['front_l','front_r','rear_l','rear_r'].forEach((name,i)=>setWheel(i,name+'.vmdl'));
    // thirdAxle(57,['trailing_l.vmdl','trailing_r.vmdl']);
    // Refit collision, seat markers, lights and hubs to your model before release.
  }
};
