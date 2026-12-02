// Rebocap V2.5 watch-lug experiment. Independent coupon; holder unchanged.
// mm; hard lugs outside, flexible band has one central eye.
part = "hard_trials_upright"; // [hard_trials_upright,hard_trials_flat,hard_single_upright,soft,assembly]
hard_bore = 2.2;
soft_bore = 2.0;
width = 20;
center_width = 10;
gap = 0.4;
od = 5.4;
strap_width = 20;
strap_thickness = 2.4;
$fn=64;
e=.025;
r=od/2;
wing=(width-center_width-2*gap)/2;
assert(wing>=3 && hard_bore>1.75 && soft_bore>1.75 && od-hard_bore>=2);
module along_y(a,b){translate([0,b,0])rotate([90,0,0])linear_extrude(b-a)children();}
module eye(a,b){along_y(a,b)translate([0,r])circle(r=r);}
module bore(d,roof=false){rr=d/2;along_y(-width/2-e,width/2+e)translate([0,r])union(){circle(d=d);if(roof)polygon([[-rr/sqrt(2),rr/sqrt(2)],[0,rr*sqrt(2)],[rr/sqrt(2),rr/sqrt(2)]]);}}
module lug(a,b){union(){eye(a,b);along_y(a,b)hull(){translate([-4.5,0])square([1,3]);translate([0,r])circle(r=r);}}}
module hard(d,roof=false){difference(){union(){translate([-15,-width/2,0])cube([11.7,width,3]);lug(-width/2,-width/2+wing);lug(width/2-wing,width/2);}bore(d,roof);}}
module soft(){difference(){union(){eye(-center_width/2,center_width/2);hull(){translate([0,-center_width/2,0])cube([1,center_width,strap_thickness]);translate([6,-strap_width/2,0])cube([1,strap_width,strap_thickness]);}translate([6-e,-strap_width/2,0])cube([24+e,strap_width,strap_thickness]);}bore(soft_bore,true);}}
module upright(d){translate([0,od,width/2])rotate([90,0,0])hard(d,false);}
module trials(up=true){for(i=[0:2])translate([i*23,0,0])if(up)upright([2.1,2.2,2.3][i]);else hard([2.1,2.2,2.3][i],true);}
if(part=="hard_trials_upright")trials(true);
else if(part=="hard_trials_flat")trials(false);
else if(part=="hard_single_upright")upright(hard_bore);
else if(part=="soft")soft();
else if(part=="assembly"){color("SlateGray")hard(hard_bore);color("Ivory")soft();color("Orange")along_y(-width/2,width/2)translate([0,r])circle(d=1.75);}
else assert(false,"Unknown part");
