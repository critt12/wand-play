// Wand Play vision helper, in a background thread so the game and wand tracker never pause.
// - "seg": person outline (selfie segmenter, 250 KB) for the grey/white thermal view
// - "hands": hand landmarks (7.8 MB): finds the hand holding the wand, the backup when the tip cannot be seen
let fs=null,seg=null,hands=null,base='',mod=null,loadQ=Promise.resolve(),wasmSrc='';
const opts=(file,d,extra)=>Object.assign({baseOptions:{modelAssetPath:base+file,delegate:d},runningMode:'VIDEO'},extra);
async function make(kind){
  // each model consumes the wasm loader's ModuleFactory, so set it up again before every model
  if(wasmSrc&&!self.ModuleFactory)(0,eval)(wasmSrc);
  const gpuOk=typeof OffscreenCanvas!=='undefined';
  const build=d=>kind==='seg'
    ?mod.ImageSegmenter.createFromOptions(fs,opts('selfie_segmenter.tflite',d,{outputConfidenceMasks:true,outputCategoryMask:false}))
    :mod.HandLandmarker.createFromOptions(fs,opts('hand_landmarker.task',d,{numHands:2,minHandDetectionConfidence:0.5,minHandPresenceConfidence:0.5,minTrackingConfidence:0.4}));
  if(gpuOk){try{return {t:await build('GPU'),dev:'GPU'};}catch(e){}}
  return {t:await build('CPU'),dev:'CPU'};
}
self.onmessage=async e=>{
  const m=e.data;
  if(m.init){
    try{
      base=m.base;
      // MediaPipe's wasm loader is a classic script; put its factory on the worker's global scope first
      wasmSrc=await (await fetch(base+'wasm/vision_wasm_internal.js')).text();(0,eval)(wasmSrc);
      mod=await import('./vision_bundle.mjs');
      fs=await mod.FilesetResolver.forVisionTasks(base+'wasm');
      postMessage({ready:true});
    }catch(err){postMessage({fail:String((err&&err.message)||err)});}
    return;
  }
  if(m.load){
    // one model at a time: loading two at once trips MediaPipe's shared wasm loader
    loadQ=loadQ.then(async()=>{
      try{const r=await make(m.load);if(m.load==='seg')seg=r.t;else hands=r.t;postMessage({loaded:m.load,dev:r.dev});}
      catch(err){postMessage({loadFail:m.load,err:String((err&&err.message)||err)});}
    });
    return;
  }
  if(m.frame){
    const out={ts:m.ts};const t0=performance.now();
    try{
      if(m.seg&&seg){
        const r=seg.segmentForVideo(m.frame,m.ts);const cm=r&&r.confidenceMasks&&r.confidenceMasks[0];
        if(cm){const f=cm.getAsFloat32Array();const u=new Uint8Array(f.length);for(let i=0;i<f.length;i++)u[i]=f[i]*255;out.mask=u;out.mw=cm.width;out.mh=cm.height;}
        if(r&&r.close)r.close();
        out.segMs=performance.now()-t0;
      }
      if(m.hands&&hands){const t1=performance.now();const r=hands.detectForVideo(m.frame,m.ts);out.hands=(r&&r.landmarks||[]).map(h=>h.map(p=>[p.x,p.y]));out.scores=((r&&(r.handedness||r.handednesses))||[]).map(c=>c&&c[0]?c[0].score:1);out.handMs=performance.now()-t1;}
    }catch(err){out.err=String((err&&err.message)||err);}
    try{m.frame.close();}catch(_){}
    postMessage(out,out.mask?[out.mask.buffer]:[]);
  }
};
