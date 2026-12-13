// Wand Play vision helper, in a background thread so the game and wand tracker never pause.
// - "seg": person outline (selfie segmenter, 250 KB) for the grey/white thermal view
// - "hands": hand landmarks (7.8 MB): finds the hand holding the wand, the backup when the tip cannot be seen
// - "pose": body pose (5.8 MB): wrists and elbows even when a hand is tiny or points at the camera; it also tells the
//   hand model where to look, so hands are searched in a zoomed-in picture of the player (v32)
let fs=null,seg=null,hands=null,pose=null,crop=null,cc=null,cx=null,nLook=0,base='',mod=null,loadQ=Promise.resolve(),wasmSrc='';
const opts=(file,d,extra)=>Object.assign({baseOptions:{modelAssetPath:base+file,delegate:d},runningMode:'VIDEO'},extra);
async function make(kind){
  // each model consumes the wasm loader's ModuleFactory, so set it up again before every model
  if(wasmSrc&&!self.ModuleFactory)(0,eval)(wasmSrc);
  const gpuOk=typeof OffscreenCanvas!=='undefined';
  const build=d=>kind==='seg'
    ?mod.ImageSegmenter.createFromOptions(fs,opts('selfie_segmenter.tflite',d,{outputConfidenceMasks:true,outputCategoryMask:false}))
    :kind==='pose'?mod.PoseLandmarker.createFromOptions(fs,opts('pose_landmarker_lite.task',d,{numPoses:1,minPoseDetectionConfidence:0.4,minPosePresenceConfidence:0.4,minTrackingConfidence:0.4}))
    :mod.HandLandmarker.createFromOptions(fs,opts('hand_landmarker.task',d,{numHands:2,minHandDetectionConfidence:0.5,minHandPresenceConfidence:0.5,minTrackingConfidence:0.4}));
  // v33 FIX 1: the body pose runs on the processor, so the graphics chip is left for the game and the hand model
  if(gpuOk&&kind!=='pose'){try{return {t:await build('GPU'),dev:'GPU'};}catch(e){}}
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
      try{const r=await make(m.load);if(m.load==='seg')seg=r.t;else if(m.load==='pose')pose=r.t;else hands=r.t;postMessage({loaded:m.load,dev:r.dev});}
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
      if(m.hands&&pose&&m.pose!==false){   // v33 FIX 2: the main thread skips the pose on some looks once the wand hand is known
const t2=performance.now();const r=pose.detectForVideo(m.frame,m.ts);const L=r&&r.landmarks&&r.landmarks[0];
        if(L){out.pose=L.map(p=>[p.x,p.y,p.visibility==null?1:p.visibility]);
          // where to look for hands: around the shoulders, elbows and wrists, at least a third of the picture, kept 4:3, moved smoothly
          let x0=1,y0=1,x1=0,y1=0;for(const i of [11,12,13,14,15,16,19,20]){const q=L[i];if(!q||(q.visibility!=null&&q.visibility<0.3))continue;x0=Math.min(x0,q.x);x1=Math.max(x1,q.x);y0=Math.min(y0,q.y);y1=Math.max(y1,q.y);}
          if(x1>x0){const W=m.frame.width,H=m.frame.height,a=W/H;let cw=Math.max((x1-x0)*1.6+0.12,0.34),ch=Math.max((y1-y0)*1.6+0.12,0.34);
            if(cw*W/(ch*H)<a)cw=ch*H*a/W;else ch=cw*W/a/H;cw=Math.min(1,cw);ch=Math.min(1,ch);const mx=(x0+x1)/2,my=(y0+y1)/2;
            const c={x:Math.min(1-cw,Math.max(0,mx-cw/2)),y:Math.min(1-ch,Math.max(0,my-ch/2)),w:cw,h:ch};
            if(crop){const k=Math.abs(c.w-crop.w)>0.15||Math.abs(c.x-crop.x)>0.2?1:0.35;for(const q of ['x','y','w','h'])crop[q]+=(c[q]-crop[q])*k;}else crop=c;}}
        else crop=null;
        out.poseMs=performance.now()-t2;}
      if(m.hands&&hands){const t1=performance.now();let img=m.frame,C=null;nLook++;
        // v33 FIX 7: once the wand hand is known, look closely at just that hand (every 5th look: the wide view, to find other hands)
        let use=crop;if(m.focus&&nLook%5){const f=m.focus,w=Math.min(1,Math.max(0.2,f.r*2));   // same shape as the frame: equal fractions of width and height
          use={x:Math.min(1-w,Math.max(0,f.x-w/2)),y:Math.min(1-w,Math.max(0,f.y-w/2)),w,h:w};}
        if(use&&use.w<0.9&&typeof OffscreenCanvas!=='undefined'){const W=m.frame.width,H=m.frame.height;if(!cc){cc=new OffscreenCanvas(W,H);cx=cc.getContext('2d');}
          C={...use};cx.drawImage(m.frame,C.x*W,C.y*H,C.w*W,C.h*H,0,0,W,H);img=cc;}
        const r=hands.detectForVideo(img,m.ts);out.hands=(r&&r.landmarks||[]).map(h=>h.map(p=>C?[C.x+p.x*C.w,C.y+p.y*C.h]:[p.x,p.y]));out.crop=C;
        out.scores=((r&&(r.handedness||r.handednesses))||[]).map(c=>c&&c[0]?c[0].score:1);out.handMs=performance.now()-t1;}
    }catch(err){out.err=String((err&&err.message)||err);}
    try{m.frame.close();}catch(_){}
    postMessage(out,out.mask?[out.mask.buffer]:[]);
  }
};
