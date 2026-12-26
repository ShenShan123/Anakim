* Anakim shunt segmented, 64 paths. See docs/modules.md.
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

.subckt sys_shunt_segmented_64 vin out vdd vss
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
Rtap31 ref31 ref32 'rk*1k'
Rtap32 ref32 ref33 'rk*1k'
Rtap33 ref33 ref34 'rk*1k'
Rtap34 ref34 ref35 'rk*1k'
Rtap35 ref35 ref36 'rk*1k'
Rtap36 ref36 ref37 'rk*1k'
Rtap37 ref37 ref38 'rk*1k'
Rtap38 ref38 ref39 'rk*1k'
Rtap39 ref39 ref40 'rk*1k'
Rtap40 ref40 ref41 'rk*1k'
Rtap41 ref41 ref42 'rk*1k'
Rtap42 ref42 ref43 'rk*1k'
Rtap43 ref43 ref44 'rk*1k'
Rtap44 ref44 ref45 'rk*1k'
Rtap45 ref45 ref46 'rk*1k'
Rtap46 ref46 ref47 'rk*1k'
Rtap47 ref47 ref48 'rk*1k'
Rtap48 ref48 ref49 'rk*1k'
Rtap49 ref49 ref50 'rk*1k'
Rtap50 ref50 ref51 'rk*1k'
Rtap51 ref51 ref52 'rk*1k'
Rtap52 ref52 ref53 'rk*1k'
Rtap53 ref53 ref54 'rk*1k'
Rtap54 ref54 ref55 'rk*1k'
Rtap55 ref55 ref56 'rk*1k'
Rtap56 ref56 ref57 'rk*1k'
Rtap57 ref57 ref58 'rk*1k'
Rtap58 ref58 ref59 'rk*1k'
Rtap59 ref59 ref60 'rk*1k'
Rtap60 ref60 ref61 'rk*1k'
Rtap61 ref61 ref62 'rk*1k'
Rtap62 ref62 ref63 'rk*1k'
Rtap63 ref63 ref64 'rk*1k'
Rtap64 ref64 vdd 'rk*1k'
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
Xcell24 vin ref25 bus3 vdd vss tapcell
Xcell25 vin ref26 bus3 vdd vss tapcell
Xcell26 vin ref27 bus3 vdd vss tapcell
Xcell27 vin ref28 bus3 vdd vss tapcell
Xcell28 vin ref29 bus3 vdd vss tapcell
Xcell29 vin ref30 bus3 vdd vss tapcell
Xcell30 vin ref31 bus3 vdd vss tapcell
Xcell31 vin ref32 bus3 vdd vss tapcell
Xcell32 vin ref33 bus4 vdd vss tapcell
Xcell33 vin ref34 bus4 vdd vss tapcell
Xcell34 vin ref35 bus4 vdd vss tapcell
Xcell35 vin ref36 bus4 vdd vss tapcell
Xcell36 vin ref37 bus4 vdd vss tapcell
Xcell37 vin ref38 bus4 vdd vss tapcell
Xcell38 vin ref39 bus4 vdd vss tapcell
Xcell39 vin ref40 bus4 vdd vss tapcell
Xcell40 vin ref41 bus5 vdd vss tapcell
Xcell41 vin ref42 bus5 vdd vss tapcell
Xcell42 vin ref43 bus5 vdd vss tapcell
Xcell43 vin ref44 bus5 vdd vss tapcell
Xcell44 vin ref45 bus5 vdd vss tapcell
Xcell45 vin ref46 bus5 vdd vss tapcell
Xcell46 vin ref47 bus5 vdd vss tapcell
Xcell47 vin ref48 bus5 vdd vss tapcell
Xcell48 vin ref49 bus6 vdd vss tapcell
Xcell49 vin ref50 bus6 vdd vss tapcell
Xcell50 vin ref51 bus6 vdd vss tapcell
Xcell51 vin ref52 bus6 vdd vss tapcell
Xcell52 vin ref53 bus6 vdd vss tapcell
Xcell53 vin ref54 bus6 vdd vss tapcell
Xcell54 vin ref55 bus6 vdd vss tapcell
Xcell55 vin ref56 bus6 vdd vss tapcell
Xcell56 vin ref57 bus7 vdd vss tapcell
Xcell57 vin ref58 bus7 vdd vss tapcell
Xcell58 vin ref59 bus7 vdd vss tapcell
Xcell59 vin ref60 bus7 vdd vss tapcell
Xcell60 vin ref61 bus7 vdd vss tapcell
Xcell61 vin ref62 bus7 vdd vss tapcell
Xcell62 vin ref63 bus7 vdd vss tapcell
Xcell63 vin ref64 bus7 vdd vss tapcell
Xsum0 bus0 out vss combiner
Xsum1 bus1 out vss combiner
Xsum2 bus2 out vss combiner
Xsum3 bus3 out vss combiner
Xsum4 bus4 out vss combiner
Xsum5 bus5 out vss combiner
Xsum6 bus6 out vss combiner
Xsum7 bus7 out vss combiner
Rload vdd out 'rk*1k*4/64'
.ends sys_shunt_segmented_64
