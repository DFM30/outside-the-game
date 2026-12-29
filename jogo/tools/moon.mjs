import {execFileSync} from 'node:child_process'
import {mkdirSync} from 'node:fs'
mkdirSync('assets/moon',{recursive:true})
let seed=317,random=()=> (seed=seed*16807%2147483647)/2147483647
for(let id of ['bridge','lock','book','stone','paper']){
let w=['stone','paper'].includes(id)?64:480,h=w==64?64:270,buf=Buffer.alloc(w*h*4)
function rect(x,y,a,b,c,t=1){
 let v=parseInt(c,16)
 for(let j=Math.max(0,Math.floor(y));j<Math.min(h,Math.floor(y+b));j++)for(let i=Math.max(0,Math.floor(x));i<Math.min(w,Math.floor(x+a));i++){
 let k=(j*w+i)*4;for(let n=0;n<3;n++)buf[k+n]=buf[k+n]*(1-t)+((v>>(16-8*n))&255)*t;buf[k+3]=255}}
function glow(x,y,r,c){for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++){let f=1-Math.hypot(i,j)/r;if(f>0)rect(x+i,y+j,1,1,c,f*f*.85)}}
function tower(x,y,s){
for(let j=0;j<s;j++){let b=3+Math.floor(j/5);rect(x-b,y+j,b*2,1,'15213a');rect(x-b+2,y+j,b*2-4,1,'596486');rect(x-b+2,y+j,2,1,'abb3b9');rect(x+b-5,y+j,4,1,'353d61');if(j%12==0)rect(x-b,y+j,2*b,1,'202742')}
for(let j=0;j<s-6;j++)rect(x+Math.sin(j*.18)*3,y+6+j,2,1,'f4ce8b')
rect(x-2,y,5,5,'fff3ac')}
if(w>64){
rect(0,0,w,h,'131a34');glow(240,100,218,'687d9b')
for(let i=0;i<200;i++)rect(random()*480,random()*114,1,1,'e2d6b8',random())
for(let z=0;z<3;z++)for(let x=0;x<w;x+=3){
let y=85+z*20+Math.sin(x*.034+z)*9,sz=random()*32+12
rect(x,y,3,h,['354365','233354','17233f'][z])
for(let i=0;i<sz;i++){let d=i*.21*(1+(i%8)*.05);rect(x-d,y-sz+i,2*d+1,2,['354365','233354','17233f'][z])}}
for(let j=0;j<150;j++){let y=120+random()*150;rect(0,y,w,2,'284965',.28);rect(random()*480,y,random()*45,1,'69bac4',.34)}
for(let x of [61,414]){
tower(x,61,97);tower(x-22,98,63);tower(x+23,85,74);glow(x,110,60,'ffd980')
for(let j=0;j<16;j++){let a=random()*75+5;rect(x-a,155+j*7,a*2,5,'669fb9',.16)}}
for(let u of [0,1])for(let k=0;k<9;k++){
let x=u?480-random()*46:random()*46,y=101+k*19
rect(x-5,y-114,10,120,'101528')
for(let j=0;j<83;j++){let a=(6+j*.38)*(1+random()*.25);rect(x-a,y-122+j,a*2,3,j%19<3?'242c47':'111831')}}
if(id=='lock'){
glow(239,90,103,'c28c79')
for(let i=0;i<480;i++){
let a=i*Math.PI/240
for(let d of [93,96,101,110])rect(240+Math.sin(a)*d,138+Math.cos(a)*d,2,2,'f8ca81',.77)
if(i%10==0)rect(240+Math.sin(a)*106,138+Math.cos(a)*106,3,3,'ffe398')}
for(let side of [95,385]){tower(side,78,110);glow(side,91,60,'f1af47')}
}
if(id=='book'){
rect(25,43,430,186,'1c1525');rect(27,45,426,181,'975635');rect(31,47,418,175,'533041')
for(let x=37;x<444;x++){let d=Math.abs(x-240),y=55+5*Math.cos(d/48);rect(x,y,1,156,'ad7c54');rect(x,y,1,153,'e2c692');rect(x,y,1,149,'f3dca8');if(d<14)rect(x,y,1,153,'603334',.5*(1-d/14))}
rect(238,56,4,163,'73413b');rect(243,51,6,34,'ac4144')
}
}else if(id=='stone'){tower(14,17,39);tower(48,14,42);tower(31,3,55);rect(4,56,55,5,'272644');rect(7,56,49,2,'dab074')}
else{for(let i=2;i<62;i++){let y=11+random()*2;rect(i,y,1,42,'8a573d');rect(i,y,1,39,'d3a066');rect(i,y+2,1,34+random()*3,'ffe4ac');rect(i,15,1,1,'efc68a')}for(let i=0;i<43;i++)rect(random()*57+3,random()*32+16,1,1,'92562b',.22)}
execFileSync('convert',['-size',w+'x'+h,'-depth','8','rgba:-','-sample',w*2+'x'+h*2,'PNG32:assets/moon/'+id+'.png'],{input:buf})}
