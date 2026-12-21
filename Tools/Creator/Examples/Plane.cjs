'use strict';
module.exports={
  base:'nlw_s_3', author:'studio', id:'trainer',
  title:'Northline Trainer', description:'Single-seat propeller plane with fixed landing gear.',
  icon:'../Example.png',
  configure({drive,object}){
    drive.Speed=2200;
    drive.Response=1.6;
    const propeller=object(drive.Rotor);
    const controls=object(drive.Yoke);
    if(propeller===controls)throw Error('Check the propeller and yoke');
  }
};
