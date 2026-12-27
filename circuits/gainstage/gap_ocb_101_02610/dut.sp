* Analog Circuits SKY130, ocb_sky130_101_02610. See docs/source-audit.md.
.subckt gap_ocb_101_02610 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 n4 n7 vss ${nmos} ${width}
${prefix}8 n5 n11 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n4 n8 vss ${nmos} ${width}
${prefix}13 vout1 n12 vdd vdd ${pmos} ${mir}
G14 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 vout1 1p
R18 n4 vout1 10k
R19 n4 vout1 10k
${prefix}20 vout1 n5 n9 vss ${nmos} ${width}
${prefix}21 vout1 n13 vdd vdd ${pmos} ${mir}
G22 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n13 n13 vdd vdd ${pmos} ${mir}
G24 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 vout1 1p
.ends gap_ocb_101_02610
