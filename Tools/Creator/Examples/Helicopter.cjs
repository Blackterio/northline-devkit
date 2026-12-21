'use strict';
module.exports={
  base:'nlw_frogger', author:'studio', id:'rescue',
  title:'Northline Rescue', description:'Five-seat helicopter with a conventional tail rotor.',
  icon:'../Example.png',
  configure({drive,object,vector}){
    drive.Speed=1550;
    drive.Response=1.5;
    // Keep the rotor hubs linked to the body rig. Move them to match your own model.
    const rotor=object(drive.Rotor);
    const tail=object(drive.Tail);
    if(rotor===tail)throw Error('Use two separate rotor objects');
    // rotor.Position=vector([0,0,120]);
    // drive.DiscRadius=205;
  }
};
