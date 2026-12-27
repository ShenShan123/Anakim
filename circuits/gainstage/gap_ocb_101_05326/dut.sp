* Analog Circuits SKY130, ocb_sky130_101_05326. See docs/source-audit.md.
.subckt gap_ocb_101_05326 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 n4 n8 vss ${nmos} ${width}
${prefix}8 n5 n13 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n13 n13 vdd vdd ${pmos} ${mir}
G11 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n5 n9 vss ${nmos} ${width}
${prefix}13 vout1 n14 vdd vdd ${pmos} ${mir}
G14 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
G16 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n5 vout1 1p
${prefix}18 vout1 n5 n10 vss ${nmos} ${width}
${prefix}19 vout1 n15 vdd vdd ${pmos} ${mir}
G20 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
G22 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 vout1 1p
${prefix}24 vout1 n5 n11 vss ${nmos} ${width}
${prefix}25 vout1 n16 vdd vdd ${pmos} ${mir}
G26 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n16 n16 vdd vdd ${pmos} ${mir}
G28 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R29 n5 vout1 10k
R30 n5 n6 10k
C31 n6 vout1 1p
.ends gap_ocb_101_05326
