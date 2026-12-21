'use strict';
const assert=require('node:assert/strict');

// Distances are local inches. Reference existing nodes so links survive a model change.
function fittings(root,drive,component,dir) {
  const kind=drive.Kind||'Road', objects=new Map();
  function visit(o){ objects.set(o.__guid,o); for(const child of o.Children||[])visit(child); }
  visit(root);
  function object(link){
    const target=objects.get(link?.go);
    assert(target,'Missing object reference');
    return target;
  }
  function model(file){
    assert(typeof file==='string' && /^[a-z0-9_/-]+\.vmdl$/.test(file) &&
      !file.startsWith('/') && !file.includes('//'),'Expected a local model name such as body.vmdl');
    return 'models/'+dir+'/'+file;
  }
  function vector(xyz){
    assert(Array.isArray(xyz)&&xyz.length===3&&xyz.every(Number.isFinite),'Expected [x,y,z] in inches');
    return xyz.join(',');
  }
  function setBody(file){
    const path=model(file);
    const chassis=drive.Housing||component('NLWAppearance').Chassis;
    const renderer=object(chassis).Components.find(c=>chassis.component_id?
      c.__guid===chassis.component_id:/^Sandbox\.(Skinned)?ModelRenderer$/.test(c.__type));
    assert(renderer?.Model,'Missing body renderer');
    for(const c of root.Components)if(c.__type==='Sandbox.ModelCollider'&&c.Model===renderer.Model)c.Model=path;
    renderer.Model=path;
    if(drive.Housing)drive.Shell=path;
  }
  function setWheel(index,file){
    const hub=object(drive.Wheels?.[index]);
    const renderers=[hub,...(hub.Children||[])].flatMap(o=>o.Components)
      .filter(c=>/^Sandbox\.(Skinned)?ModelRenderer$/.test(c.__type));
    assert.equal(renderers.length,1,'Expected one renderer on wheel '+index);
    renderers[0].Model=model(file);
  }
  function thirdAxle(inches,models){
    assert(['Road','Hovercar','Rocket','Fire'].includes(kind),'This rig cannot carry a tandem axle');
    assert(Number.isFinite(inches)&&inches>0,'Expected positive axle spacing');
    drive.TrailingAxle=inches;
    if(models!==undefined){
      assert(Array.isArray(models)&&models.length===2,'Supply [left,right] models');
      drive.TrailingWheelModels=models.map(model);
    }
  }
  function hover({speed,jets,fold=true}){
    assert(kind==='Road'||kind==='Hovercar','Choose Road or Hovercar for hover flight');
    assert(Number.isFinite(speed)&&speed>0&&Array.isArray(jets)&&jets.length&&typeof fold==='boolean','Invalid hover settings');
    if(kind==='Road')drive.HoverEnabled=true;
    drive.Speed=speed;
    drive.Jets=jets.map(vector);
    drive.FoldHoverWheels=fold;
  }
  function fixedGuns(mounts,barrel=0){
    assert(['Road','Hovercar','Rocket'].includes(kind),'Select a car for fixed guns');
    assert(Array.isArray(mounts)&&mounts.length>0&&Number.isFinite(barrel)&&barrel>=0,'Invalid gun positions or barrel length');
    drive.Armament=1;
    drive.Guns=mounts.map(vector);
    drive.Barrel=barrel;
  }
  return {drive,kind,object,vector,setBody,setWheel,thirdAxle,hover,fixedGuns};
}
module.exports={fittings};
