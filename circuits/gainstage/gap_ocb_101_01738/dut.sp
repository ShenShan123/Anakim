* Analog Circuits SKY130, ocb_sky130_101_01738. See docs/source-audit.md.
.subckt gap_ocb_101_01738 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
${prefix}7 n6 n4 n9 vss ${nmos} ${width}
${prefix}8 n6 n14 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n10 vss ${nmos} ${width}
${prefix}13 n6 n15 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
G16 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n6 n11 vss ${nmos} ${width}
${prefix}18 vout1 n16 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 vout1 n6 n12 vss ${nmos} ${width}
${prefix}23 vout1 n17 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n7 1p
R28 n7 vout1 10k
.ends gap_ocb_101_01738
