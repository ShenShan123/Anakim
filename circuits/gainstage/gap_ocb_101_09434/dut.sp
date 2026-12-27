* Analog Circuits SKY130, ocb_sky130_101_09434. See docs/source-audit.md.
.subckt gap_ocb_101_09434 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 n5 vout1 1p
R8 n4 n7 10k
C9 n7 n6 1p
R10 n4 vout1 10k
C11 n4 vout1 1p
${prefix}12 n8 n4 n10 vss ${nmos} ${width}
${prefix}13 n8 n14 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
G16 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n8 n6 n11 vss ${nmos} ${width}
${prefix}18 n8 n15 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n15 n15 vdd vdd ${pmos} ${mir}
G21 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 vout1 n8 n12 vss ${nmos} ${width}
${prefix}23 vout1 n16 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_09434
