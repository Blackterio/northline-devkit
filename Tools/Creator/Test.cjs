// Run from the kit with node Tools/Creator/Test.cjs. No files are written.
'use strict';
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {build,templates}=require('./Build.cjs');
const {checkTree,parse}=require('./Check.cjs');
const prototype=require('./Vehicle.cjs');
const source=templates(), stock=path.join(source,'Assets/registrations/nlw');
const catalog=fs.readFileSync(path.join(__dirname,'Vehicle-Catalog.md'),'utf8');
const ids=[...catalog.matchAll(/registrations\/nlw\/([a-z0-9_]+)\.sent\)/g)].map(m=>m[1]);
const kinds=new Set();
assert(ids.length>0 && new Set(ids).size===ids.length);
function generate(spec,folder=__dirname){
  const {files}=build(spec,folder,source);
  const result=checkTree(files);kinds.add(result.base);
  const [key,prefab]=[...files].find(([name])=>name.endsWith('.prefab'));
  assert(![...files.keys()].some(n=>/\.(cs|csx|cjs|js|dll)$/.test(n)));
  assert(!prefab.includes('vehicles/nlw/weather/'),'Base PNG leaked into project '+key);
  return parse(prefab).RootObject.Components.find(c=>c.__type==='NLWDrive');
}
for(const base of ids)generate({...prototype,base});
const fixtures=path.join(__dirname,'Examples');
const sky=generate(require('./Examples/SkySix.cjs'),fixtures);
assert(sky.HoverEnabled&&sky.Armament===1&&sky.Guns.length===2&&sky.Jets.length===2&&sky.TrailingAxle===57);
assert(sky.Wheels.length===4 && !sky.FoldHoverWheels);
for(const name of ['Plane','Helicopter'])generate(require('./Examples/'+name+'.cjs'),fixtures);
const bad=[
  ['nlw_havok','Rotor'],['nlw_f_20','GearHubs'],['nlw_t_42','Hubs'],['nlw_utility','Hitch']
];
for(const [base,field] of bad){
  assert.throws(()=>generate({...prototype,base,configure({drive}){delete drive[field];}}),new RegExp(field));
}
assert.throws(()=>generate({...prototype,base:'nlw_aggressor_mk3'}),/host-specific/);
assert.throws(()=>generate({...prototype,configure({drive}){drive.HoverEnabled=true;}}),/Speed/);
assert.throws(()=>generate({...prototype,configure({drive}){drive.Armament=1;}}),/Guns/);
assert.throws(()=>generate({...prototype,configure({drive}){drive.Wheels.push(...drive.Wheels.slice(2));}}),/wheel/);
assert.throws(()=>generate({...prototype,configure({thirdAxle}){thirdAxle(42,['a.vmdl','b.vmdl']);}}),/Missing local resource/);
assert.throws(()=>generate({...prototype,base:'nlw_r_9',configure({hover}){hover({speed:1000,jets:[[0,0,0]]});}}),/Road/);
const all=fs.readdirSync(stock).filter(f=>f.endsWith('.sent')&&!['nlw_aggressor_mk3.sent','northline_lift.sent','northline_field.sent','northline_pump.sent'].includes(f));
assert.deepEqual(ids.slice().sort(),all.map(f=>f.slice(0,-5)).sort());
console.log({templates:ids.length,kinds:kinds.size,examples:4,rejected:bad.length+6});
