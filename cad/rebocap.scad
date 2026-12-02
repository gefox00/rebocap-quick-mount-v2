// Rebocap quick mount V2.5-alpha watch-lug. Independent implementation, dimensions in mm.
/* [Output] */
part = "assembly"; // [assembly,mount,holder,male,female,torso,keeper,hinge_hard,hinge_soft,hinge_trials,pin_coupon,hole_coupon,mesh_coupon,plain_coupon]
orientation = "edge"; // [flat,edge]
body = "forearm"; // [hand,wrist,forearm,upper_arm,foot,ankle,shin,thigh,chest,waist]
/* [Fit] */
circumference = 0;
male_length = 0;
female_length = 0;
hole_count = 0;
/* [Hinge] */
hard_bore = 2.2;
soft_bore = 2.0;
knuckle_gap = 0.4;
center_width = 10;
back_clearance = 0.4;
chamfer = 0.3;
teardrop = true;
/* [Band] */
band_width = 20;
band_thickness = 2.4;
solid_end = 40;
hex_af = 6;
hex_web = 1.5;
hex_corner = 0.5;
mesh_enabled = true;
/* [Single TPU mushroom] */
pin_stem = 5.0;
pin_head_af = 6.5;
pin_neck = 2.6;
pin_head_height = 2.0;
pin_root = 0.8;
/* [Hidden] */
$fn=64;
e=0.025;
// Frozen holder envelope and contact geometry, V2.1 validated PLA specimen.
W=48; L=45; D=13; back=3; stop=3; lip=9; lip_len=22.5; taper=4;
wall=3-0.25/2; underlip=13-3+0.20; inner_edge=W/2-lip+0.25/2;
// Watch lugs: rigid outer ears, one central flexible eye. Skin-side axis.
barrel=5.4; r=barrel/2; hinge_w=20;
wing=(hinge_w-center_width-2*knuckle_gap)/2;
mount_drop=barrel+back_clearance;
pivot=W/2-r; root=8;
filament=1.75; pitch=hex_af+hex_web; pin_tip=8; hole_tip=7;
function preset(b)=b=="hand"?200:b=="wrist"?170:b=="forearm"?264:b=="upper_arm"?300:b=="foot"?250:b=="ankle"?230:b=="shin"?330:b=="thigh"?550:b=="waist"?850:950;
C=circumference>0?circumference:preset(body);
N=hole_count>0?hole_count:(C<150?1:C<220?5:9);
// Nominal flat wrap, middle adjustment hole. Curvature/stretch not calibrated.
T=C-2*(pivot+root)+pin_tip+hole_tip+(N-1)*pitch/2;
M=male_length>0?male_length:max(30,round(T*.4));
F=female_length>0?female_length:max(hole_tip+(N-1)*pitch+hex_af/2+10,T-M);
torso_body=body=="chest"||body=="waist";
assert(knuckle_gap>=0.3 && wing>=3 && back_clearance>=0.3 && back_clearance<back && center_width>=6 && hard_bore>filament && soft_bore>filament && barrel>hard_bore+2*chamfer+1);
assert(band_width>=hinge_w && band_thickness>1 && hex_web>=1 && hex_corner>=0);
assert(pin_stem<hex_af && pin_head_af>hex_af && pin_neck>=band_thickness && pin_head_height>0);
assert(N>=1 && N==floor(N) && M>=20 && F>=hole_tip+(N-1)*pitch+hex_af/2+5);
assert(band_width/2>hex_af/sqrt(3)+pitch*sqrt(3)/4+2,"Mesh side margin too small");
echo(body=body, circumference=C, male=M, female=F, holes=N, pivot_span=2*pivot, pin_cut_length=19.8);

// Frozen contact cross-section, extruded parallel to Y. Positive Y is the closed end.
module along_y(y0,y1){translate([0,y1,0])rotate([90,0,0])linear_extrude(y1-y0)children();}
module rail_section(){polygon([[W/2-wall,back-e],[W/2,back-e],[W/2,D],[inner_edge,D],[inner_edge,underlip],[W/2-wall,underlip]]);}
module rails(){for(sign=[-1,1])scale([sign,1,1])along_y(-taper,L/2)rail_section();}
module rail_envelope(){
 // Linear exit ramp from the full height to the back plate.
 hull(){translate([-W/2-e,0,0])cube([W+2*e,lip_len,D]);translate([-W/2-e,-taper,0])cube([W+2*e,0.04,back]);}
}
module holder(){union(){translate([-W/2,-L/2,0])cube([W,L,back]);translate([-W/2,L/2-stop,0])cube([W,stop,D]);intersection(){rails();rail_envelope();}}}

// Local hinge coordinates: bore runs along Y, axis at Z=r.
module bore_profile(d,roof=true){rr=d/2;translate([0,r])union(){circle(d=d);if(roof)polygon([[-rr/sqrt(2),rr/sqrt(2)],[0,rr*sqrt(2)],[rr/sqrt(2),rr/sqrt(2)]]);}}
module eye(a,b){along_y(a,b)translate([0,r])circle(r=r);}
module lug_profile(){hull(){translate([0,r])circle(r=r);translate([-r,mount_drop-e])square([2*r,.6+e]);}}
module bore_end(y,d,dir){translate([0,y,r])rotate([dir==1?-90:90,0,0])cylinder(h=chamfer+e,d1=d+2*chamfer,d2=d);}
module hard_lugs(d,roof=false){difference(){union(){along_y(-hinge_w/2,-hinge_w/2+wing)lug_profile();along_y(hinge_w/2-wing,hinge_w/2)lug_profile();}
 along_y(-hinge_w/2-e,hinge_w/2+e)bore_profile(d,roof);
 if(chamfer>0)for(a=[-hinge_w/2,hinge_w/2-wing]){bore_end(a-e,d,1);bore_end(a+wing+e,d,-1);}
}}
module soft_eye(d,w=band_width){difference(){union(){eye(-center_width/2,center_width/2);
 translate([0,-center_width/2,0])cube([r+knuckle_gap+e,center_width,band_thickness]);
 hull(){translate([r+knuckle_gap,-center_width/2,0])cube([e,center_width,band_thickness]);translate([root,-w/2,0])cube([e,w,band_thickness]);}}
 along_y(-hinge_w/2-e,hinge_w/2+e)bore_profile(d,teardrop);
}}
module mount(roof=false){union(){translate([0,0,mount_drop])holder();for(sign=[-1,1])scale([sign,1,1])translate([pivot,0,0])hard_lugs(hard_bore,roof);}}
module mount_print(){if(orientation=="edge")translate([0,0,L/2])rotate([-90,0,0])mount(false);else mount(teardrop);}

// Hexagonal hole: nominal AF measured between parallel flats; rounded tips preserve AF.
module hex2(af,rad=hex_corner){a=af/2;rr=min(rad,a/3);if(rr>0)offset(r=rr)polygon([for(i=[0:5])let(q=30+60*i,R=(a-rr)/cos(30))[R*cos(q),R*sin(q)]]);else polygon([for(i=[0:5])let(q=30+60*i,R=a/cos(30))[R*cos(q),R*sin(q)]]);}
module cut_hex(x,y,t=band_thickness){translate([x,y,-e])linear_extrude(t+2*e)hex2(hex_af);}
module strip(len,w=band_width,t=band_thickness){cr=2;linear_extrude(t)translate([len/2,0])offset(r=cr)square([len-2*cr,w-2*cr],center=true);}
function last_hole(len,n)=len-hole_tip-(n-1)*pitch;
module lightening(len,limit){ // two staggered rows; solid end zones and closure field excluded.
 lo=solid_end+hex_af/2;hi=min(len-solid_end,limit)-hex_af/2;
 if(mesh_enabled && hi>=lo)for(row=[0,1])let(start=lo+row*pitch/2)if(hi>=start)for(x=[start:pitch:hi])cut_hex(x,(row-.5)*pitch*sqrt(3)/2);
}
module band_blank(len,female=false,n=N){difference(){strip(len);if(female)for(i=[0:n-1])cut_hex(len-hole_tip-i*pitch,0);lightening(len,female?last_hole(len,n)-hex_af/2-hex_web:len);}}
module pin_disk(d,z,hex=false){translate([0,0,z])linear_extrude(e)if(hex)hex2(d,min(hex_corner,d/8));else circle(d=d);}
module mushroom(stem=pin_stem,head=pin_head_af){
 // Circular stem and rounded hex head. Gradual undercut and root reinforcement.
 union(){hull(){pin_disk(stem+2*pin_root,-e);pin_disk(stem,pin_root);}translate([0,0,-e])cylinder(d=stem,h=pin_neck+2*e);hull(){pin_disk(stem,pin_neck-e);pin_disk(head,pin_neck+pin_head_height*.60,true);}hull(){pin_disk(head,pin_neck+pin_head_height*.60,true);pin_disk(head-0.8,pin_neck+pin_head_height-e,true);}}
}
module male(){union(){soft_eye(soft_bore);translate([root,0,0])band_blank(M);translate([root+M-pin_tip,0,band_thickness-e])mushroom();}}
module female(){union(){soft_eye(soft_bore);translate([root,0,0])band_blank(F,true);}}
module torso(){ // 20 mm stock Velcro: 22 x 4 mm pass-through, TPU adapter.
 union(){soft_eye(soft_bore,30);translate([root,0,0])difference(){strip(28,30);translate([20,0,-e])linear_extrude(band_thickness+2*e)offset(r=.8)square([2.4,20.4],center=true);}}}
module keeper(){linear_extrude(7)difference(){offset(r=2.1)square([band_width-.4,4.5],center=true);offset(r=.5)square([band_width-.4,4.5],center=true);}}
module hard_coupon_raw(d,roof=false){union(){hard_lugs(d,roof);translate([-r-12,-hinge_w/2,mount_drop])cube([12+2*r,hinge_w,back]);}}
module hard_coupon(d){if(orientation=="edge")translate([0,0,hinge_w/2])rotate([-90,0,0])hard_coupon_raw(d);else hard_coupon_raw(d,teardrop);}
module soft_coupon(){union(){soft_eye(soft_bore);translate([root,0,0])strip(22);}}
module hinge_trials(){for(j=[0:2])translate([j*24,0,0])hard_coupon([2.1,2.2,2.3][j]);}
module pin_coupon(){for(j=[0:2],i=[0:1])translate([i*29,j*26,0])union(){strip(22);translate([14,0,band_thickness-e])mushroom([5,5.5][i],[6.3,6.5,6.7][j]);translate([5,0,band_thickness-e])linear_extrude(.4)text(str(i+1,"-",j+1),size=2.5,halign="center",valign="center");}}
module hole_coupon(){difference(){strip(65);for(i=[0:6])cut_hex(9+i*pitch,0);}}
module mesh_coupon(){band_blank(120);}
module plain_coupon(){strip(120);}
module assembly(){color("SlateGray")mount();for(sign=[-1,1])color("Orchid")scale([sign,1,1])translate([pivot,0,0])if(torso_body)torso();else if(sign==1)male();else female();}
assert(len([for(p=["assembly","mount","holder","male","female","torso","keeper","hinge_hard","hinge_soft","hinge_trials","pin_coupon","hole_coupon","mesh_coupon","plain_coupon"])if(p==part) p])==1,"Unknown part");
if(part=="assembly")assembly();
else if(part=="mount")mount_print();
else if(part=="holder")holder();
else if(part=="male")male();
else if(part=="female")female();
else if(part=="torso")torso();
else if(part=="keeper")keeper();
else if(part=="hinge_hard")hard_coupon(hard_bore);
else if(part=="hinge_soft")soft_coupon();
else if(part=="hinge_trials")hinge_trials();
else if(part=="pin_coupon")pin_coupon();
else if(part=="hole_coupon")hole_coupon();
else if(part=="mesh_coupon")mesh_coupon();
else if(part=="plain_coupon")plain_coupon();
