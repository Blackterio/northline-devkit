// Static checks for the author project. Never executes code in a project being inspected.
'use strict';
const fs=require('node:fs'),path=require('node:path');
const assert=require('node:assert/strict');
const {validateRig}=require('./Rules.cjs');

function parse(text) {
  return JSON.parse(text,(key,value,context)=>{
    if(typeof value==='number' && Number.isInteger(value) && !Number.isSafeInteger(value)){
      assert(context?.source && JSON.rawJSON,'Use Node 22.12+ to preserve 64-bit bodygroup masks');
      return JSON.rawJSON(context.source);
    }
    return value;
  });
}
function format(obj) {
  return JSON.stringify(obj,(k,v)=>{
    if(typeof v==='number')assert(Number.isFinite(v),'Non-finite value in '+k);
    return v;
  },2)+'\n';
}
function walk(value,fn) {
  if(!value||typeof value!=='object'||JSON.isRawJSON?.(value))return;
  fn(value);
  for(const v of Object.values(value))walk(v,fn);
}
function checkId(s) {
  assert(typeof s==='string' && /^[a-z][a-z0-9_]{2,19}$/.test(s) && !s.includes('__') &&
    !s.endsWith('_') && !/^(con|prn|aux|nul|com\d|lpt\d)$/.test(s),'Invalid author or vehicle ID: '+s);
}
function png(b) {
  assert(b.length>=33 && b.length<=4194304 && b.subarray(0,8).toString('hex')==='89504e470d0a1a0a','Use a PNG up to 4 MiB');
  for(const offset of [16,20])assert(b.readUInt32BE(offset)>0 && b.readUInt32BE(offset)<=2048,'Icon must be at most 2048 × 2048');
}
function checkTree(files) {
  function one(re) {
    const found=[...files.keys()].filter(x=>re.test(x));
    assert.equal(found.length,1,'Expected one '+re);
    return found[0];
  }
  const read=p=>{assert(files.has(p),'Missing '+p);return parse(files.get(p).toString().replace(/^\uFEFF/,''));};
  const sb=one(/^[^/]+\.sbproj$/), project=read(sb);
  assert(project.Type==='addon' && project.Metadata?.ParentPackage==='facepunch.sandbox','Target Sandbox');
  assert(!project.Metadata.StartupScene && !project.IsStandaloneOnly && !project.IncludeSourceFiles,'Use an addon without a startup scene or source upload');
  assert(!project.Mounts?.length && !project.PackageReferences?.length && !project.EditorReferences?.length,'Unexpected mount or package reference');
  assert(Number(project.Metadata.WorkshopId)!==3856802766,'Never target the base item');
  const sent=one(/^Assets\/registrations\/nlw_addons\/[^/]+\/[^/]+\.sent$/);
  const [,author,id]=sent.match(/^Assets\/registrations\/nlw_addons\/([^/]+)\/([^/]+)\.sent$/);
  checkId(author);checkId(id);
  const key=author+'__'+id, dir='nlw_addons/'+author+'/'+id, car='vehicles/'+dir, reg=read(sent);
  assert.equal(project.Ident,'nlw_'+key);
  assert.equal(sb,project.Ident+'.sbproj');
  assert.equal(reg.Prefab,car+'.prefab');assert.equal(reg.LocalIcon,car+'.png');
  assert(reg.Title && !reg.Developer && /^Vehicle\/Northline Workshop\/(Cars\/(Muscle|Sedan|Sport|Super|Compact|Coupe|SUV|Off-Road|Pickup|Van|Wagon|Truck|ATV|Bikes|Special)|Planes|Helicopters|Air|Water|Trailers)$/.test(reg.Category),'Unsupported spawn category');
  for(const rel of [sent.slice(7),reg.Prefab,reg.LocalIcon]){
    assert(project.Resources.split(/\r?\n/).includes(rel),'Missing publish rule '+rel);
    assert(read('Assets/'+rel+'.meta').guid,'Missing metadata for '+rel);
  }
  png(files.get('Assets/'+reg.LocalIcon));
  const root=read('Assets/'+reg.Prefab).RootObject;
  assert.equal(root.Name,key);
  const parts=t=>root.Components.filter(c=>c.__type===t);
  assert.equal(parts('NLWDrive').length,1,'Keep the shared NLWDrive');
  assert.equal(parts('Sandbox.Rigidbody').length,1,'One rigidbody is required');
  const drive=parts('NLWDrive')[0],serv=parts('NorthlineService')[0];
  if(serv) {
    assert.equal(serv.PresetModel,key);assert.equal(serv.CarTitle,reg.Title);
    assert(drive.Handling && drive.Wheels?.length>=2 && drive.DriverSeat && drive.RiderSeats?.length,'Incomplete road setup');
    assert(drive.Handling.TankCapacity>0 && drive.Handling.ForwardRatios?.every(x=>Number.isFinite(x)&&x>0),'Invalid tank or gear ratios');
  }
  const ids=new Map();
  walk(root,o=>{if(o.__guid){assert(!ids.has(o.__guid),'Duplicate GUID '+o.__guid);ids.set(o.__guid,o);}});
  validateRig(root,ids,dir);
  const pathFields=/\.(vmdl|prefab|vsnd|sprite|png|vmat|surface)$/i;
  walk(root,o=>{
    for(const k of ['component_id','go'])if(typeof o[k]==='string')assert(ids.has(o[k]),'Unresolved '+k+': '+o[k]);
    if(o._type==='component' && o.go && o.component_id)
      assert(ids.get(o.go).Components?.some(c=>c.__guid===o.component_id),'Component is bound to the wrong object');
    for(const v of Object.values(o))if(typeof v==='string'&&pathFields.test(v)){
      assert(!v.includes('..') && !v.includes(':') && !v.includes('\\') && !v.startsWith('/'),'Use relative game paths: '+v);
      if(v.includes('/nlw_addons/')){
        assert(['models','vehicles','sounds'].some(prefix=>v.startsWith(prefix+'/'+dir+'/')),'Unexpected vehicle dependency '+v);
        assert(files.has('Assets/'+v) || (v.endsWith('.vsnd')&&files.has('Assets/'+v.slice(0,-5)+'.wav')),'Missing local resource '+v);
      }
    }
  });
  return {key,base:drive.Kind||'Road',category:reg.Category,objectsAndComponents:ids.size};
}

function checkFolder(folder) {
  const files=new Map();
  for(const f of fs.readdirSync(folder,{withFileTypes:true,recursive:true})){
    if(!f.isFile())continue;
    const full=path.join(f.parentPath,f.name),rel=path.relative(folder,full).replaceAll('\\','/');
    assert(!/^(Code|Libraries)\//i.test(rel),'Unexpected code library: '+rel);
    if(!rel.startsWith('Assets/')&&!rel.endsWith('.sbproj'))continue;
    assert(!/\.(cs|csx|dll|cjs|js|exe)$/i.test(rel),'Keep scripts outside the add-on: '+rel);
    if(rel.endsWith('_c')||rel.includes('.generated.'))continue;
    assert(!/^Assets\/(?:scripts\/northline\.csx|scripts\/nlw_|models\/nlw_catalog\/|registrations\/nlw\/|vehicles\/nlw\/|sounds\/nlw\/)/.test(rel),'Do not ship base files: '+rel);
    files.set(rel,/\.(sent|prefab|sbproj|meta|png)$/.test(rel)?fs.readFileSync(full):null);
  }
  return checkTree(files);
}
if(require.main===module){
  if(!process.argv[2])throw Error('Usage: node Check.cjs <addon folder>');
  console.log(checkFolder(path.resolve(process.argv[2])));
}
module.exports={parse,format,walk,checkId,png,checkTree,checkFolder};
