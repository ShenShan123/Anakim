* Anakim flash edge, 32 paths. See docs/modules.md.
* Adapted SkyWater gates. Copyright 2020 The SkyWater PDK Authors, Apache-2.0.
.subckt hd_inv_1 a y vdd vss
${prefix}h0_0 vss a y vss ${nmos} ${width}
${prefix}h0_1 vdd a y vdd ${pmos} ${mir}
.ends hd_inv_1

.subckt hd_nand2_1 a b y vdd vss
${prefix}h0_0 y a vdd vdd ${pmos} ${mir}
${prefix}h0_1 vdd b y vdd ${pmos} ${mir}
${prefix}h0_2 vss b h0_7 vss ${nmos} ${width}
${prefix}h0_3 h0_7 a y vss ${nmos} ${width}
.ends hd_nand2_1

.subckt compare sig ref high low vdd vss
Esoft x vss vol='0.5*vd*(1-tanh(128*(v(sig,ref)/vd+0.5/32)))'
Xdecision x high vdd vss hd_inv_1
Xbar high low vdd vss hd_inv_1
.ends compare

.subckt boundary left rightb ref out vdd vss
Xpair left rightb off vdd vss hd_nand2_1
Xenable off on vdd vss hd_inv_1
Ebuffer drive vss ref vss 1
${prefix}pickn out on drive vss ${nmos} ${width}
${prefix}pickp out off drive vdd ${pmos} ${mir}
.ends boundary

.subckt sys_flash_edge_32 vin out vdd vss
Rtap0 vss ref1 'rk*1k'
Rtap1 ref1 ref2 'rk*1k'
Rtap2 ref2 ref3 'rk*1k'
Rtap3 ref3 ref4 'rk*1k'
Rtap4 ref4 ref5 'rk*1k'
Rtap5 ref5 ref6 'rk*1k'
Rtap6 ref6 ref7 'rk*1k'
Rtap7 ref7 ref8 'rk*1k'
Rtap8 ref8 ref9 'rk*1k'
Rtap9 ref9 ref10 'rk*1k'
Rtap10 ref10 ref11 'rk*1k'
Rtap11 ref11 ref12 'rk*1k'
Rtap12 ref12 ref13 'rk*1k'
Rtap13 ref13 ref14 'rk*1k'
Rtap14 ref14 ref15 'rk*1k'
Rtap15 ref15 ref16 'rk*1k'
Rtap16 ref16 ref17 'rk*1k'
Rtap17 ref17 ref18 'rk*1k'
Rtap18 ref18 ref19 'rk*1k'
Rtap19 ref19 ref20 'rk*1k'
Rtap20 ref20 ref21 'rk*1k'
Rtap21 ref21 ref22 'rk*1k'
Rtap22 ref22 ref23 'rk*1k'
Rtap23 ref23 ref24 'rk*1k'
Rtap24 ref24 ref25 'rk*1k'
Rtap25 ref25 ref26 'rk*1k'
Rtap26 ref26 ref27 'rk*1k'
Rtap27 ref27 ref28 'rk*1k'
Rtap28 ref28 ref29 'rk*1k'
Rtap29 ref29 ref30 'rk*1k'
Rtap30 ref30 ref31 'rk*1k'
Rtap31 ref31 vdd 'rk*1k'
Xdecision1 vin ref1 high1 low1 vdd vss compare
Xdecision2 vin ref2 high2 low2 vdd vss compare
Xdecision3 vin ref3 high3 low3 vdd vss compare
Xdecision4 vin ref4 high4 low4 vdd vss compare
Xdecision5 vin ref5 high5 low5 vdd vss compare
Xdecision6 vin ref6 high6 low6 vdd vss compare
Xdecision7 vin ref7 high7 low7 vdd vss compare
Xdecision8 vin ref8 high8 low8 vdd vss compare
Xdecision9 vin ref9 high9 low9 vdd vss compare
Xdecision10 vin ref10 high10 low10 vdd vss compare
Xdecision11 vin ref11 high11 low11 vdd vss compare
Xdecision12 vin ref12 high12 low12 vdd vss compare
Xdecision13 vin ref13 high13 low13 vdd vss compare
Xdecision14 vin ref14 high14 low14 vdd vss compare
Xdecision15 vin ref15 high15 low15 vdd vss compare
Xdecision16 vin ref16 high16 low16 vdd vss compare
Xdecision17 vin ref17 high17 low17 vdd vss compare
Xdecision18 vin ref18 high18 low18 vdd vss compare
Xdecision19 vin ref19 high19 low19 vdd vss compare
Xdecision20 vin ref20 high20 low20 vdd vss compare
Xdecision21 vin ref21 high21 low21 vdd vss compare
Xdecision22 vin ref22 high22 low22 vdd vss compare
Xdecision23 vin ref23 high23 low23 vdd vss compare
Xdecision24 vin ref24 high24 low24 vdd vss compare
Xdecision25 vin ref25 high25 low25 vdd vss compare
Xdecision26 vin ref26 high26 low26 vdd vss compare
Xdecision27 vin ref27 high27 low27 vdd vss compare
Xdecision28 vin ref28 high28 low28 vdd vss compare
Xdecision29 vin ref29 high29 low29 vdd vss compare
Xdecision30 vin ref30 high30 low30 vdd vss compare
Xdecision31 vin ref31 high31 low31 vdd vss compare
Xedge0 vdd low1 vss out vdd vss boundary
Xedge1 high1 low2 ref1 out vdd vss boundary
Xedge2 high2 low3 ref2 out vdd vss boundary
Xedge3 high3 low4 ref3 out vdd vss boundary
Xedge4 high4 low5 ref4 out vdd vss boundary
Xedge5 high5 low6 ref5 out vdd vss boundary
Xedge6 high6 low7 ref6 out vdd vss boundary
Xedge7 high7 low8 ref7 out vdd vss boundary
Xedge8 high8 low9 ref8 out vdd vss boundary
Xedge9 high9 low10 ref9 out vdd vss boundary
Xedge10 high10 low11 ref10 out vdd vss boundary
Xedge11 high11 low12 ref11 out vdd vss boundary
Xedge12 high12 low13 ref12 out vdd vss boundary
Xedge13 high13 low14 ref13 out vdd vss boundary
Xedge14 high14 low15 ref14 out vdd vss boundary
Xedge15 high15 low16 ref15 out vdd vss boundary
Xedge16 high16 low17 ref16 out vdd vss boundary
Xedge17 high17 low18 ref17 out vdd vss boundary
Xedge18 high18 low19 ref18 out vdd vss boundary
Xedge19 high19 low20 ref19 out vdd vss boundary
Xedge20 high20 low21 ref20 out vdd vss boundary
Xedge21 high21 low22 ref21 out vdd vss boundary
Xedge22 high22 low23 ref22 out vdd vss boundary
Xedge23 high23 low24 ref23 out vdd vss boundary
Xedge24 high24 low25 ref24 out vdd vss boundary
Xedge25 high25 low26 ref25 out vdd vss boundary
Xedge26 high26 low27 ref26 out vdd vss boundary
Xedge27 high27 low28 ref27 out vdd vss boundary
Xedge28 high28 low29 ref28 out vdd vss boundary
Xedge29 high29 low30 ref29 out vdd vss boundary
Xedge30 high30 low31 ref30 out vdd vss boundary
Xedge31 high31 vdd ref31 out vdd vss boundary
.ends sys_flash_edge_32
