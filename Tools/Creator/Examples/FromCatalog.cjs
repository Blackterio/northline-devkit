'use strict';
// Pass a stock registration ID as the third argument after the output directory.
const base=process.argv[4];
if(!base)throw Error('Append a template ID such as nlw_r_9 or nlw_utility');
module.exports={
  author:'studio', id:'prototype', base,
  title:'Northline Prototype', description:'Northline test vehicle based on '+base,
  icon:'../Example.png',
  configure({kind,drive,component}){
    console.log('Mode',kind,'Mass',component('Sandbox.Rigidbody').MassOverride,'Seats',drive.RiderSeats?.length||0);
    // Keep your edits here. The builder will validate the finished prefab.
  }
};
