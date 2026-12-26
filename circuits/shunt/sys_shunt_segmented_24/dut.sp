* Anakim shunt segmented, 24 paths. See docs/modules.md.
* Adapted SkyWater gates. Copyright 2020 The SkyWater PDK Authors, Apache-2.0.
.subckt hd_nand2_1 a b y vdd vss
${prefix}h0_0 y a vdd vdd ${pmos} ${mir}
${prefix}h0_1 vdd b y vdd ${pmos} ${mir}
${prefix}h0_2 vss b h0_7 vss ${nmos} ${width}
${prefix}h0_3 h0_7 a y vss ${nmos} ${width}
.ends hd_nand2_1

.subckt tapcell sig ref bus vdd vss
Xsense sig ref gate vdd vss hd_nand2_1
${prefix}pass node gate bus vdd ${pmos} ${mir}
Rpull node vss 'rk*1k'
.ends tapcell

.subckt combiner bus out vss
Rcombine bus out 'rk*100'
Rterm bus vss 'rk*200k'
.ends combiner

.subckt sys_shunt_segmented_24 vin out vdd vss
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
Rtap24 ref24 vdd 'rk*1k'
Xcell0 vin ref1 bus0 vdd vss tapcell
Xcell1 vin ref2 bus0 vdd vss tapcell
Xcell2 vin ref3 bus0 vdd vss tapcell
Xcell3 vin ref4 bus0 vdd vss tapcell
Xcell4 vin ref5 bus0 vdd vss tapcell
Xcell5 vin ref6 bus0 vdd vss tapcell
Xcell6 vin ref7 bus0 vdd vss tapcell
Xcell7 vin ref8 bus0 vdd vss tapcell
Xcell8 vin ref9 bus1 vdd vss tapcell
Xcell9 vin ref10 bus1 vdd vss tapcell
Xcell10 vin ref11 bus1 vdd vss tapcell
Xcell11 vin ref12 bus1 vdd vss tapcell
Xcell12 vin ref13 bus1 vdd vss tapcell
Xcell13 vin ref14 bus1 vdd vss tapcell
Xcell14 vin ref15 bus1 vdd vss tapcell
Xcell15 vin ref16 bus1 vdd vss tapcell
Xcell16 vin ref17 bus2 vdd vss tapcell
Xcell17 vin ref18 bus2 vdd vss tapcell
Xcell18 vin ref19 bus2 vdd vss tapcell
Xcell19 vin ref20 bus2 vdd vss tapcell
Xcell20 vin ref21 bus2 vdd vss tapcell
Xcell21 vin ref22 bus2 vdd vss tapcell
Xcell22 vin ref23 bus2 vdd vss tapcell
Xcell23 vin ref24 bus2 vdd vss tapcell
Xsum0 bus0 out vss combiner
Xsum1 bus1 out vss combiner
Xsum2 bus2 out vss combiner
Rload vdd out 'rk*1k*4/24'
.ends sys_shunt_segmented_24
