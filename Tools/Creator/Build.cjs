// Node 22+. Only run Vehicle.cjs files you trust. No npm dependencies.
'use strict';
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const { checkTree, checkId, png, parse, format, walk } = require('./Check.cjs');
const { fittings } = require('./Fittings.cjs');
const text = file => fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '');
const read = file => parse(text(file));
const guid = key => {
  const b = crypto.createHash('sha256').update('northline/car/1/' + key).digest();
  b[6] = (b[6] & 15) | 128;
  b[8] = (b[8] & 63) | 128;
  return b.toString('hex', 0, 16).replace(/(.{8})(.{4})(.{4})(.{4})(.{12})/, '$1-$2-$3-$4-$5');
};

function templates() {
  const kit=path.resolve(__dirname,'../..');
  if(fs.existsSync(path.join(kit,'Assets/registrations/nlw/aster_64.sent')))return kit;
  const local=path.resolve(__dirname,'../../../../northline_workshop');
  if(fs.existsSync(path.join(local,'northline_workshop.sbproj')))return local;
  throw Error('Missing templates. Extract the complete Northline Dev Kit, including Assets and LICENSE.');
}

function build(spec, directory, source = templates()) {
  const { author, id, base, title, description, icon, configure } = spec;
  checkId(author); checkId(id);
  assert(typeof base === 'string' && /^[a-z0-9_]+$/.test(base), 'Use a stock registration ID');
  assert(base !== 'nlw_aggressor_mk3', 'The Aggressor uses a host-specific spawn restriction. Choose a different aircraft.');
  assert(typeof title === 'string' && title.trim() && title.length <= 80 && !/[<>\x00-\x1f]/.test(title), 'Invalid title');
  assert(typeof description === 'string' && description.trim() && !/[<>\x00-\x1f]/.test(description), 'Invalid description');
  assert(typeof icon==='string' && icon,'Choose a PNG icon');
  const bytes = fs.readFileSync(path.resolve(directory,icon));
  png(bytes);
  const assets = path.join(source,'Assets');
  const donor = read(path.join(assets,'registrations/nlw',base+'.sent'));
  assert(donor.Category.startsWith('Vehicle/Northline Workshop/') && !donor.Category.endsWith('/Service'), 'Select a vehicle');
  assert.equal(donor.Prefab,'vehicles/nlw/'+base+'.prefab');
  const data = read(path.join(assets,donor.Prefab));
  const root = data.RootObject;
  const key = author+'__'+id, name = 'nlw_'+key, dir = 'nlw_addons/'+author+'/'+id;
  const stem = 'vehicles/'+dir, sent = 'registrations/'+dir+'.sent';
  const guids = new Map();
  walk(root,o=>{
    if(!o.__guid) return;
    assert(!guids.has(o.__guid),'Duplicate GUID in stock prefab');
    guids.set(o.__guid,guid(key+'/'+o.__guid));
  });
  walk(root,o=>{
    for(const k of ['__guid','component_id','go']) if(typeof o[k]==='string'){
      assert(guids.has(o[k]),'Unresolved '+k+' in stock prefab');
      o[k]=guids.get(o[k]);
    }
  });
  root.Name=key;
  const one = (items,label) => {
    assert.equal(items.length,1,'Expected one '+label+', found '+items.length);
    return items[0];
  };
  const component = type => one(root.Components.filter(o=>o.__type===type),type);
  const nodes=[];
  walk(root,o=>{ if(o.__guid && Array.isArray(o.Components))nodes.push(o); });
  const node = label => one(nodes.filter(o=>o.Name===label),label);
  const drive = component('NLWDrive');
  const kind=drive.Kind||'Road';
  const service = root.Components.find(o=>o.__type==='NorthlineService');
  if(service) Object.assign(service,{CarTitle:title,PresetModel:key});
  if(base==='jobuilt_hauler_270' && !drive.TrailingAxle) drive.TrailingAxle=59.8;
  function setMass(kg) {
    const body=component('Sandbox.Rigidbody');
    assert(Number.isFinite(kg)&&kg>0&&body.MassOverride>0,'Expected a positive mass in kg');
    for(const k of ['SpringRate','DampingRate','FrontAntiRollRate','RearAntiRollRate'])
      if(Number.isFinite(drive.Handling?.[k]))drive.Handling[k]=Math.round(drive.Handling[k]*kg/body.MassOverride);
    body.MassOverride=drive.CurbMass=kg;
  }
  function replaceAsset(from,to) {
    assert(typeof from==='string' && from.includes('/') && typeof to==='string' && to.includes('/'+dir+'/'),
      'Keep custom resources under '+dir);
    let count=0;
    walk(root,o=>{ for(const k of Object.keys(o))if(o[k]===from){o[k]=to;count++;} });
    assert(count,'No matching resource: '+from);
  }
  const registration = { LocalIcon:stem+'.png', Prefab:stem+'.prefab', Title:title, Description:description,
    Category:donor.Category, Developer:false, __references:[], __version:0 };
  if(configure) {
    const result=configure({base,root,component,node,registration,setMass,replaceAsset,dir,
      ...fittings(root,drive,component,dir),
      guid:label=>guid(key+'/custom/'+label)});
    assert(!result?.then,'configure must be synchronous');
  }
  assert.equal(drive.Kind||'Road',kind,'Choose a compatible base instead of changing Kind');
  const paint=root.Components.find(c=>c.__type==='NLWAppearance');
  const sharedAtlas=paint?.AtlasPath?.match(/^vehicles\/nlw\/weather\/([a-z0-9_]+)\.png$/);
  if(sharedAtlas){
    paint.AtlasKey=sharedAtlas[1];
    delete paint.AtlasPath;
  }
  const project=read(path.join(__dirname,'Sandbox.sbproj.in'));
  project.Title=title;project.Ident=name;
  project.Resources=[sent,stem+'.prefab',stem+'.png',stem+'/*.png','models/'+dir+'/*.vmdl',
    'models/'+dir+'/*.vmat','sounds/'+dir+'/*.vsnd'].join('\n');
  const files=new Map();
  function asset(rel,value) {
    files.set('Assets/'+rel,value);
    files.set('Assets/'+rel+'.meta',format({guid:guid('asset/'+rel)}));
  }
  asset(stem+'.prefab',format(data));
  asset(stem+'.png',bytes);
  asset(sent,format(registration));
  files.set('LICENSE',text(path.join(source,'LICENSE')));
  // Optional original artwork and sounds. Each author controls only this vehicle's paths.
  if(spec.assets) {
    const folder=path.resolve(directory,spec.assets);
    for(const f of fs.readdirSync(folder,{recursive:true,withFileTypes:true})) {
      if(f.isSymbolicLink())throw Error('Remove links from your assets folder');
      if(!f.isFile())continue;
      const full=path.join(f.parentPath,f.name),rel=path.relative(folder,full).replaceAll('\\','/');
      assert(['models','sounds','vehicles'].some(k=>rel.startsWith(k+'/'+dir+'/')),'Wrong asset namespace: '+rel);
      assert(!/[\x00-\x1f:*?!\\]/.test(rel),'Invalid resource name: '+rel);
      if(rel.endsWith('_c')||rel.includes('.generated.'))continue;
      assert(/\.(png|jpg|tga|vmat|vmdl|dmx|fbx|obj|gltf|glb|bin|wav|vsnd|meta)$/i.test(rel),'Unexpected asset: '+rel);
      if(/\.(vmdl|vmat|vsnd|wav|png)$/i.test(rel) && (!rel.endsWith('.png') || rel.startsWith('vehicles/'))){
        const resource=rel.replace(/\.wav$/i,'.vsnd');
        if(!project.Resources.split('\n').includes(resource))project.Resources+='\n'+resource;
      }
      files.set('Assets/'+rel,fs.readFileSync(full));
    }
  }
  files.set(name+'.sbproj',format(project));
  checkTree(files);
  return {name,files};
}

function writeNew(out,files) {
  fs.mkdirSync(out); // Never overwrite an artist's existing project or Workshop item ID.
  for(const [rel,value] of files) {
    const target=path.resolve(out,rel);
    assert(target.startsWith(path.resolve(out)+path.sep));
    fs.mkdirSync(path.dirname(target),{recursive:true});
    fs.writeFileSync(target,value,{flag:'wx'});
  }
}

if(require.main===module) {
  const [file,out]=process.argv.slice(2);
  if(!file||!out)throw Error('Usage: node Build.cjs <Vehicle.cjs> <new folder>');
  const config=path.resolve(file);
  const {name,files}=build(require(config),path.dirname(config),process.env.NORTHLINE_WORKSHOP_ROOT);
  writeNew(out,files);
  console.log('Open '+path.resolve(out,name+'.sbproj'));
}
module.exports={build,writeNew,templates};
