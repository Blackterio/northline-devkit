'use strict';
const assert=require('node:assert/strict');

function validateRig(root,ids,dir){
  const one=type=>{
    const found=root.Components.filter(c=>c.__type===type);
    assert.equal(found.length,1,'Expected one '+type);
    return found[0];
  };
  const d=one('NLWDrive'),kind=d.Kind||'Road',arms=d.Armament??0;
  const road=['Road','Bike','Quad','Hovercar','Rocket','Fire'].includes(kind);
  const trailer=kind==='Trailer', wheels=d.Wheels||[];
  const validNumber=v=>Number.isFinite(v)&&v>0;
  const pos=v=>typeof v==='string' && v.split(',').length===3 &&
    v.split(',').every(n=>n.trim()!==''&&Number.isFinite(Number(n)));
  const points=(a,key)=>assert(Array.isArray(a)&&a.length>0&&a.every(pos),'Expected XYZ positions in '+key);
  const object=(ref,label)=>{
    const o=ids.get(ref?.go);
    assert(o && Array.isArray(o.Components),'Missing object '+label);
    return o;
  };
  const bound=(ref,label)=>{
    const o=object(ref,label),c=o.Components.find(c=>c.__guid===ref.component_id);
    assert(c,'Missing component '+label);
    return c;
  };
  const n=(list,count,key)=>assert(Array.isArray(list)&&list.length===count,'Expected '+count+' entries in '+key);
  assert(road||['Heli','Plane','Airship','Pack','Tank','Water','Trailer'].includes(kind),'Unsupported Kind '+kind);
  assert(validNumber(one('Sandbox.Rigidbody').MassOverride),'Invalid mass');
  assert(Array.isArray(wheels)&&new Set(wheels.map(w=>w.go)).size===wheels.length,'Repeated wheel object');
  for(const w of wheels)object(w,'Wheels');
  if(!trailer){
    one('NLWDamage');one('NLWAudio');
    assert(d.DriverSeat?.component_id && d.RiderSeats?.some(s=>s.component_id===d.DriverSeat.component_id),'Missing driver in RiderSeats');
    for(const ref of d.RiderSeats){
      const seat=bound(ref,'RiderSeats');
      assert.equal(seat.__type,road?'NLWSeat':'NLWPilot','Wrong seat type');
      object(seat.SeatPosition,'SeatPosition');object(seat.EyePosition,'EyePosition');
      assert(seat.ExitPoints?.length,'Missing seat exits');
      for(const exit of seat.ExitPoints)object(exit,'ExitPoints');
    }
  }
  if(road){
    n(wheels,4,'Wheels (add a third axle with TrailingAxle)');
    one('NorthlineService');one('NLWCamera');one('NLWLamps');
    const paint=one('NLWAppearance'),body=bound(paint.Chassis,'Chassis');
    assert(body.Model && body.Model===one('Sandbox.ModelCollider').Model,'Body and model collider must match');
    assert(paint.AtlasPath?.startsWith('vehicles/'+dir+'/') || /^[a-z0-9_]+$/.test(paint.AtlasKey||''),'Missing local AtlasPath or shared AtlasKey');
    assert.equal(d.CurbMass,one('Sandbox.Rigidbody').MassOverride,'Use setMass to synchronize mass');
    points(d.FramePoints,'FramePoints');
    assert(d.FrameCounts?.every(x=>Number.isInteger(x)&&x>=4)&&d.FrameCounts.reduce((a,b)=>a+b,0)===d.FramePoints.length,'Invalid FrameCounts');
    assert(validNumber(d.WheelRadius)&&validNumber(d.Wheelbase)&&validNumber(d.TrackWidth),'Invalid wheel geometry');
    assert(d.Handling?.ForwardRatios?.length && d.Handling.ForwardRatios.every(validNumber),'Missing forward gears');
    if(d.TrailingAxle!==undefined)assert(d.TrailingAxle===0||(!['Bike','Quad'].includes(kind)&&validNumber(d.TrailingAxle)),'Invalid TrailingAxle');
    if(d.TrailingWheelModels!=null){
      n(d.TrailingWheelModels,2,'TrailingWheelModels');
      assert(d.TrailingAxle>0&&d.TrailingWheelModels.every(p=>typeof p==='string'&&p.endsWith('.vmdl')),'Missing tandem axle or wheel models');
    }
    if(kind==='Bike'||kind==='Quad')object(d.Fork,'Fork');
    if(d.HoverEnabled!=null)assert(typeof d.HoverEnabled==='boolean'&&(!d.HoverEnabled||kind==='Road'),'HoverEnabled requires Road');
    if(d.FoldHoverWheels!=null)assert(typeof d.FoldHoverWheels==='boolean','Invalid FoldHoverWheels');
    if(d.HoverEnabled||kind==='Hovercar'||kind==='Rocket'){
      assert(validNumber(d.Speed),'Set a positive Speed');
      points(d.Jets,'Jets');
    }
    if(kind==='Fire'){
      assert.equal(arms,4);object(d.Turret,'Turret');object(d.Cannon,'Cannon');
    }else if(arms!==0){
      assert(arms===1&&['Road','Hovercar','Rocket'].includes(kind),'Unsupported road armament');
      points(d.Guns,'Guns');
      assert(Number.isFinite(d.Barrel??0)&&(d.Barrel??0)>=0,'Invalid Barrel');
    }
  }else{
    assert(!d.HoverEnabled&&!d.TrailingAxle&&!d.TrailingWheelModels,'Road options require a road rig');
    assert(d.Shell && object(d.Housing,'Housing').Components.some(c=>c.Model===d.Shell),'Mismatched Shell and Housing');
    n(d.WheelRadii,wheels.length,'WheelRadii');
    assert(d.WheelRadii.every(validNumber),'Invalid wheel radii');
    if(!trailer)assert(validNumber(d.Speed)&&validNumber(d.Response)&&validNumber(d.ViewDistance),'Invalid craft Speed, Response or ViewDistance');
    if(['Heli','Plane'].includes(kind)){
      object(d.Yoke,'Yoke');
      assert([0,1,2].includes(arms),'Unsupported aircraft armament');
      if(d.Guns?.length)points(d.Guns,'Guns');
      if(d.Rails?.length)points(d.Rails,'Rails');
    }else assert.equal(arms,kind==='Tank'?3:0,'Invalid armament for '+kind);
    if(['Heli','Pack','Airship'].includes(kind)){
      object(d.Rotor,'Rotor');object(d.Tail,'Tail');
      if(kind==='Heli')assert(validNumber(d.DiscRadius)&&validNumber(d.TailRadius),'Missing rotor radii');
    }
    if(kind==='Plane'){
      n(wheels,3,'Wheels');
      if(d.GearBoxes?.length||d.GearPins?.length||d.GearHubs?.length||!d.Rotor){
        for(const key of ['GearHubs','GearPins','GearBoxes'])n(d[key],3,key);
        points(d.GearHubs,'GearHubs');points(d.GearPins,'GearPins');
        for(const box of d.GearBoxes)assert.equal(bound(box,'GearBoxes').__type,'Sandbox.BoxCollider');
      }else object(d.Rotor,'Rotor');
    }
    if(kind==='Tank'){
      n(wheels,10,'Wheels');n(d.Hubs,10,'Hubs');points(d.Hubs,'Hubs');
      for(const key of ['Turret','Cannon','MachineGun'])object(d[key],key);
    }
    if(trailer){
      assert(!d.DriverSeat&&!d.RiderSeats?.length&&wheels.length>=2,'Invalid trailer rig');
      assert(pos(d.Hitch)&&d.Hitch.split(',').some(x=>Number(x)!==0),'Missing Hitch');
    }
  }
}
module.exports={validateRig};
