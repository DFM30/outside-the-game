shader_type canvas_item;
render_mode unshaded;
uniform vec2 focus = vec2(0.5,0.5);
uniform vec2 direction = vec2(1.0,0.0);
uniform float radius = 0.35;
uniform float tension = 0.0;
uniform float phase = 0.0;
uniform float hope = 0.0;
uniform bool still=false;
uniform float dawn = 0.0;
uniform vec2 farol_light = vec2(-10.0);
uniform vec2 prayer_light_0 = vec2(-10.0);
uniform vec2 prayer_light_1 = vec2(-10.0);
uniform vec2 prayer_light_2 = vec2(-10.0);
uniform vec2 prayer_light_3 = vec2(-10.0);
uniform vec2 prayer_light_4 = vec2(-10.0);
float prayer_halo(vec2 uv, vec2 pos){
    return 1.0-smoothstep(0.008,0.05,length((uv-pos)*vec2(1.7778,1.0)));
}
void fragment(){
    vec2 uv=UV;
    vec2 p=(uv-focus)*vec2(1.7778,1.0);
    float d=length(p);
    float aim=dot(normalize(p+vec2(0.0001)),normalize(direction+vec2(0.0001)));
    float reach=radius*(0.69+0.66*smoothstep(0.15,0.95,aim));
    float flicker=0.009*sin(TIME*7.0)+0.006*sin(TIME*17.0);
    if(still){ flicker=0.0; }
    float dark=mix(0.03,0.82,smoothstep(reach*0.22,reach+flicker,d));
    float fog=sin(uv.x*12.0+uv.y*8.0+TIME*0.18)*sin(uv.y*17.0-TIME*0.14);
    if(still){ fog=0.0; }
    float edge=smoothstep(0.24,0.75,length((uv-0.5)*vec2(1.35,1.0)));
    vec3 tint=vec3(0.018,0.027,0.055);
    if(phase>1.5 && phase<2.5) tint=vec3(0.024,0.066,0.11);
    if(phase>2.5 && phase<3.5) tint=vec3(0.065,0.04,0.025);
    if(phase>3.5 && phase<4.5) tint=vec3(0.13,0.025,0.045);
    if(phase>4.5) tint=vec3(0.024,0.043,0.032);
    tint=mix(tint,phase>4.5 ? vec3(0.07,0.10,0.075) : vec3(0.15,0.035,0.05),tension*edge*0.6);
    tint=mix(tint,vec3(0.13,0.10,0.06),hope*0.8);
    tint=mix(tint,vec3(0.88,0.58,0.31),dawn);
    float prayer_glow=max(max(prayer_halo(uv,prayer_light_0),prayer_halo(uv,prayer_light_1)),max(prayer_halo(uv,prayer_light_2),max(prayer_halo(uv,prayer_light_3),prayer_halo(uv,prayer_light_4))));
    dark=mix(dark,min(dark,0.12),max(prayer_glow,prayer_halo(uv,farol_light))*0.88);
    COLOR=vec4(tint,clamp(dark+fog*0.045+edge*0.055-hope*0.31-dawn*0.55,0.0,0.92)+dawn*0.12);
}
