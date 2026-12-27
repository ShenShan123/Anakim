* Analog Circuits SKY130, ocb_sky130_101_00724. See docs/source-audit.md.
.subckt gap_ocb_101_00724 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n9 vss ${nmos} ${width}
${prefix}7 n5 n14 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
G10 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 n5 1p
R12 n4 vout1 10k
${prefix}13 vout1 n5 n10 vss ${nmos} ${width}
${prefix}14 vout1 n15 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n15 n15 vdd vdd ${pmos} ${mir}
G17 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 vout1 1p
${prefix}19 vout1 n5 n11 vss ${nmos} ${width}
${prefix}20 vout1 n16 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n16 n16 vdd vdd ${pmos} ${mir}
G23 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 n6 1p
R25 n6 vout1 10k
${prefix}26 vout1 n5 n12 vss ${nmos} ${width}
${prefix}27 vout1 n17 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n17 n17 vdd vdd ${pmos} ${mir}
G30 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 n7 1p
R32 n7 vout1 10k
.ends gap_ocb_101_00724
