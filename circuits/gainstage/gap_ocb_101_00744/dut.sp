* Analog Circuits SKY130, ocb_sky130_101_00744. See docs/source-audit.md.
.subckt gap_ocb_101_00744 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n7 vss ${nmos} ${width}
${prefix}7 n5 n11 vdd vdd ${pmos} ${mir}
G8 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 n5 1p
${prefix}12 vout1 n4 n8 vss ${nmos} ${width}
${prefix}13 vout1 n12 vdd vdd ${pmos} ${mir}
G14 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 vout1 1p
R18 n4 vout1 10k
R19 n4 vout1 10k
C20 n4 vout1 1p
C21 n4 vout1 1p
${prefix}22 vout1 n5 n9 vss ${nmos} ${width}
${prefix}23 vout1 n13 vdd vdd ${pmos} ${mir}
G24 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n13 n13 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_00744
