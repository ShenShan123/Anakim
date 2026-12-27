* Analog Circuits SKY130, ocb_sky130_101_07014. See docs/source-audit.md.
.subckt gap_ocb_101_07014 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
${prefix}7 n6 n4 n8 vss ${nmos} ${width}
${prefix}8 n6 n12 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
G11 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n9 vss ${nmos} ${width}
${prefix}13 n6 n13 vdd vdd ${pmos} ${mir}
G14 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
G16 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n6 n10 vss ${nmos} ${width}
${prefix}18 vout1 n14 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
G21 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n6 vout1 1p
.ends gap_ocb_101_07014
