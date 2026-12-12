// Wand Play AI helper: hand tracking in a background thread, so the game and wand tracker never pause.
let lm=null,busy=false;
self.onmessage=async e=>{
  const m=e.data;
  if(m.init){
    try{
      // MediaPipe's wasm loader is a classic script; put its factory on the worker's global scope first
      const src=await (await fetch(m.base+'wasm/vision_wasm_internal.js')).text();(0,eval)(src);
      const {FilesetResolver,HandLandmarker}=await import('./vision_bundle.mjs');
      const fs=await FilesetResolver.forVisionTasks(m.base+'wasm');
      const o=d=>({baseOptions:{modelAssetPath:m.base+'hand_landmarker.task',delegate:d},runningMode:'VIDEO',numHands:2,minHandDetectionConfidence:0.35,minHandPresenceConfidence:0.35,minTrackingConfidence:0.35});
      let dev='GPU';
      try{if(typeof OffscreenCanvas==='undefined')throw 0;lm=await HandLandmarker.createFromOptions(fs,o('GPU'));}
      catch(err){dev='CPU';lm=await HandLandmarker.createFromOptions(fs,o('CPU'));}
      postMessage({ready:true,dev});
    }catch(err){postMessage({fail:String((err&&err.message)||err)});}
    return;
  }
  if(m.frame){
    const t0=performance.now();let L=[];
    try{const r=lm.detectForVideo(m.frame,m.ts);L=(r&&r.landmarks||[]).map(h=>h.map(p=>[p.x,p.y]));}
    catch(err){postMessage({err:String((err&&err.message)||err)});}
    try{m.frame.close();}catch(_){}
    postMessage({hands:L,ms:performance.now()-t0,ts:m.ts});
  }
};
