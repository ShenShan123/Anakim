* Analog Circuits SKY130, ocb_sky130_101_09802. See docs/source-audit.md.
.subckt gap_ocb_101_09802 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}8 vout1 n11 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n4 n8 vss ${nmos} ${width}
${prefix}13 vout1 n12 vdd vdd ${pmos} ${mir}
G14 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n4 n9 vss ${nmos} ${width}
${prefix}18 vout1 n13 vdd vdd ${pmos} ${mir}
G19 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n13 n13 vdd vdd ${pmos} ${mir}
G21 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n4 n5 1p
R23 n5 vout1 10k
.ends gap_ocb_101_09802
