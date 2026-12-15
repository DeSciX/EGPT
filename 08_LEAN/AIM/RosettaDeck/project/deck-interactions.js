(function(){
 'use strict';
 const M=globalThis.StationModel, byId=id=>document.getElementById(id);
 const model=M.distribution(4);
 function renderViews(){
  const rows=M.view(model,byId('vocabulary').value);
  byId('station-views-content').innerHTML=rows.map(r=>'<div class="station-row"><strong>'+r.label+'</strong><div class="station-people">'+('● '.repeat(Number(r.count)))+'</div><p>'+r.count+' '+r.instance+'</p></div>').join('');
  byId('station-totals').textContent='Same row: ['+model.row.join(', ')+']. '+model.groups+' groups; '+model.total+' complete events.';
 }
 function renderCell(){
  const n=Number(byId('cell-choice').value),{x,y}=M.coordinates(n);
  const cells=Array.from({length:16},(_,i)=>'<span class="cell'+(i===n?' selected':'')+'">'+i+'</span>').join('');
  byId('square-view').innerHTML=cells;byId('row-view').innerHTML=cells;
  byId('cell-number').textContent=String(n);
  byId('roundtrip-result').textContent='Square position ('+x+', '+y+') → row cell '+n+' → square position ('+x+', '+y+'). The same thing returns.';
 }
 function renderBinding(){
  const node=byId('budget-result');
  try{
   const b=M.binding(Number(byId('budget-c').value),Number(byId('budget-t').value),byId('budget-mode').value);
   node.textContent='Child: C = '+b.C+', t = '+b.t+'\nParent: C = '+b.parentC+', t = '+b.parentT+'\n'+(b.accepted?'ACCEPTED':'REJECTED')+' · '+b.reason+'\nIllustration of the binding rule; no Lean compiler runs here.';
  }catch(e){node.textContent=e.message;}
 }
 function renderModel(){
  const d=M.distribution(Number(byId('fold-choice').value));byId('fold-label').textContent=String(d.folds);
  byId('model-result').textContent='One row: ['+d.row.join(', ')+']\nGroups = row.length = '+d.groups+'\nEvents = row.sum = '+d.total+'\nOccupied units = Σ index × count = '+d.occupiedUnits;
 }
 byId('station-units').innerHTML=Array.from({length:16},()=>'<span class="event-dot"></span>').join('');
 byId('vocabulary').addEventListener('change',renderViews);
 byId('cell-choice').addEventListener('input',renderCell);
 for(const id of ['budget-c','budget-t','budget-mode']) byId(id).addEventListener('input',renderBinding);
 byId('fold-choice').addEventListener('input',renderModel);
 renderViews();renderCell();renderBinding();renderModel();
 // Whole marks stay whole while the student tries equal groups.
 function ballFrame(count,x,y,cell,color,turns=0,outline=true){
  let side=1;while(side*side<count)side*=2;
  let svg=outline?'<rect x="'+x+'" y="'+y+'" width="'+side*cell+'" height="'+side*cell+'" fill="none" stroke="'+color+'" stroke-width="4"/>':'';
  for(let k=0;k<side*side;k++){
   let r=Math.floor(k/side),c=k%side;
   for(let j=0;j<turns%4;j++){const old=r;r=c;c=side-1-old;}
   svg+='<rect x="'+(x+c*cell)+'" y="'+(y+r*cell)+'" width="'+cell+'" height="'+cell+'" fill="none" stroke="#CFC4A8"/>';
   if(k<count)svg+='<circle cx="'+(x+(c+.5)*cell)+'" cy="'+(y+(r+.5)*cell)+'" r="'+cell*.23+'" fill="'+color+'"/>';
  }
  return svg;
 }
 function svgWrap(body,height=300){return '<svg viewBox="0 0 1664 '+height+'" width="1664" height="'+height+'" role="img">'+body+'</svg>';}
 function label(x,y,t){return '<text x="'+x+'" y="'+y+'" font-size="30" fill="#1F1A14">'+t+'</text>';}
 let marks=label(0,35,'Six whole marks'),balls=label(560,35,'Six balls');
 for(let i=0;i<6;i++){marks+='<path d="M'+(30+i*65)+' 95 v80" stroke="#1F4E79" stroke-width="8"/>';balls+='<circle cx="'+(590+i*65)+'" cy="135" r="20" fill="#1F4E79"/>';}
 byId('unary-ball-picture').innerHTML=svgWrap(marks+balls+label(1140,35,'The same six in a frame')+ballFrame(6,1190,65,48,'#1F4E79'),280);
 byId('pair-comparison').innerHTML=svgWrap(label(0,35,'3 balls: a pair and a leftover')+ballFrame(2,0,65,62,'#1F4E79')+ballFrame(1,165,65,62,'#B4551E')+label(830,35,'4 balls: two complete pairs')+ballFrame(2,830,65,62,'#1F4E79')+ballFrame(2,1000,65,62,'#1F4E79'),230);
 let recipes=label(0,35,'9 = 3 × 3');for(let i=0;i<3;i++)recipes+=ballFrame(3,i*160,65,62,'#1F4E79');
 const ninePicture=svgWrap(recipes,260);
 recipes+=label(830,35,'12 = 2 × (2 × 3)');
 for(let parent=0;parent<2;parent++){
  const x=830+parent*370;
  recipes+='<rect x="'+x+'" y="55" width="340" height="175" fill="none" stroke="#B4551E" stroke-width="4"/>';
  for(let child=0;child<2;child++)recipes+=ballFrame(3,x+15+child*165,75,62,'#1F4E79');
 }
 byId('prime-recipes-picture').innerHTML=svgWrap(recipes,260);
 const nineRecord=Object.freeze({...M.discoverCount(9),picture:ninePicture});
 let carriedView=M.stationView(nineRecord),discoveredRecord=null,stationNames=false;
 function renderStationCarry(){
  const v=carriedView,source=M.stationSource(v);
  byId('station-carried-picture').innerHTML=source.picture;
  byId('station-carried-summary').textContent='Same '+source.count+' balls. Same recipe: '+source.recipe.join(' × ')+'. '+(source===nineRecord?'This is the 9-ball picture from the previous arrangement lesson.':'This is your retained picture, including its orientation and grouping.');
  byId('station-parts-heading').textContent=stationNames?'One ticket part per use':'Each use of a label';
  byId('station-families-heading').textContent=stationNames?'One bus per prime family':'One family per distinct label';
  byId('station-ticket-parts').innerHTML=v.parts.map(part=>'<span class="ticket-part" data-occurrence="'+part.index+'">'+part.family+'<small>'+(stationNames?'ticket part ':'use ')+(part.index+1)+'</small></span>').join('');
  byId('station-bus-families').innerHTML=v.buses.map(bus=>'<div class="bus-family '+(stationNames?'as-bus':'')+'"><strong>'+(stationNames?'Bus ':'Family ')+bus.family+'</strong><p>'+bus.tickets.length+' '+(stationNames?'ticket part':'use')+(bus.tickets.length===1?'':'s')+'</p></div>').join('');
  byId('station-carry-caption').textContent=stationNames?'The whole arrangement is the passenger. Each prime family supplies a bus; each use supplies a ticket part. Changing these names keeps the same picture and record.':'Turn the labels into station words. No ball moves and no label is calculated again.';
  byId('station-rename').textContent=stationNames?'Read them as arrangement labels':'Read the labels as bus tickets';
  byId('station-rename').setAttribute('aria-pressed',String(stationNames));
 }
 byId('station-rename').onclick=()=>{stationNames=!stationNames;renderStationCarry();};
 byId('station-nine').onclick=()=>{carriedView=M.stationView(nineRecord);renderStationCarry();};
 byId('prime-carry').onclick=()=>{
  if(!discoveredRecord)return;
  carriedView=M.stationView(discoveredRecord);stationNames=false;renderStationCarry();
  go(sections.findIndex(section=>section.id==='station-introduction'));
 };
 renderStationCarry();
 let turns=0;
 function renderGrouping(){
  discoveredRecord=null;byId('prime-carry').disabled=true;
  const count=Number(byId('prime-count').value),size=Number(byId('prime-group').value);
  if(count===2 && size===2){
   byId('prime-arrangement').innerHTML=svgWrap(ballFrame(2,30,20,70,'#1F4E79',turns),180);
   byId('prime-fit').textContent='Two balls: there is no smaller group with at least two balls. Check the count to give it its label.';
   byId('prime-discovery-result').textContent='Try a grouping, then check all the possibilities.';return;
  }
  try{
   if(count>16)throw new RangeError('This picture holds at most 16 balls.');
   const d=M.grouping(count,size);let side=1;while(side*side<size)side*=2;
   const cell=48,width=side*cell,gap=28;let pic='';
   for(let i=0;i<d.groups;i++)pic+=ballFrame(size,i*(width+gap),20,cell,'#1F4E79',turns);
   if(d.remainder)pic+=ballFrame(d.remainder,d.groups*(width+gap),20,cell,'#B4551E',turns);
   byId('prime-arrangement').innerHTML=svgWrap(pic,220);
   byId('prime-fit').textContent=d.groups+' full group'+(d.groups===1?'':'s')+' of '+size+' + '+d.remainder+' left over = '+count+'. '+(d.fits?'Every ball fits repeated equal groups.':'This grouping cannot supply a repeated-group recipe.');
   byId('prime-discovery-result').textContent='Try a grouping, then check all the possibilities.';
  }catch(e){byId('prime-arrangement').innerHTML='';byId('prime-fit').textContent=e.message;byId('prime-discovery-result').textContent='';}
 }
 for(const id of ['prime-count','prime-group'])byId(id).addEventListener('input',renderGrouping);
 byId('prime-rotate').onclick=()=>{turns=(turns+1)%4;renderGrouping();};
 byId('prime-discover').onclick=()=>{
  try{
   const n=Number(byId('prime-count').value);if(n>16)throw new RangeError('This picture holds at most 16 balls.');
   const d=M.discoverCount(n),fits=d.trials.filter(t=>t.fits);
   const picture=byId('prime-arrangement').innerHTML;
   if(picture){discoveredRecord=Object.freeze({...d,picture});byId('prime-carry').disabled=false;}
   byId('prime-discovery-result').textContent=d.newLabel?'All '+d.trials.length+' smaller group sizes checked. No repeated group fits. New prime label: '+n+'.':'Repeated groups fit: '+fits.map(t=>t.groups+' × '+t.size).join(', ')+'. Keep splitting the groups: '+d.recipe.join(' × ')+'. No new prime label.';
  }catch(e){byId('prime-discovery-result').textContent=e.message;}
 };
 renderGrouping();
 const sections=[...document.querySelectorAll('main > section')];
 let current=0;
 function go(index){
  current=Math.max(0,Math.min(sections.length-1,index));
  sections.forEach((s,i)=>{s.hidden=i!==current;s.setAttribute('aria-hidden',String(i!==current));});
  byId('position').textContent=(current+1)+' / '+sections.length;
  byId('previous').disabled=current===0;byId('next').disabled=current===sections.length-1;
  history.replaceState(null,'','#'+sections[current].id);resize();
 }
 function resize(){
  const scale=Math.min(innerWidth/1920,(innerHeight-64)/1080);
  byId('stage').style.transform='scale('+Math.max(.1,scale)+')';
 }
 byId('previous').onclick=()=>go(current-1);byId('next').onclick=()=>go(current+1);
 byId('notes').onclick=()=>{document.body.classList.toggle('show-notes');byId('notes').setAttribute('aria-pressed',String(document.body.classList.contains('show-notes')));};
 addEventListener('keydown',e=>{
  if(/INPUT|SELECT|TEXTAREA|BUTTON/.test(e.target.tagName)) return;
  if(e.key==='ArrowRight'||e.key==='PageDown'){e.preventDefault();go(current+1);}
  if(e.key==='ArrowLeft'||e.key==='PageUp'){e.preventDefault();go(current-1);}
 });
 addEventListener('resize',resize);
 addEventListener('hashchange',()=>go(Math.max(0,sections.findIndex(s=>s.id===location.hash.slice(1)))));
 go(Math.max(0,sections.findIndex(s=>s.id===location.hash.slice(1))));
})();
