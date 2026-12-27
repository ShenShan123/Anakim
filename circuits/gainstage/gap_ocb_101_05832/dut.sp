* Analog Circuits SKY130, ocb_sky130_101_05832. See docs/source-audit.md.
.subckt gap_ocb_101_05832 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
G8 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
G10 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
R12 vin1 vout1 10k
${prefix}13 n5 n4 n8 vss ${nmos} ${width}
${prefix}14 n5 n13 vdd vdd ${pmos} ${mir}
G15 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n13 n13 vdd vdd ${pmos} ${mir}
G17 n13 vss cur='v(vdd,vss)*vb*10u/vd'
R18 n4 vout1 10k
C19 n4 vout1 1p
${prefix}20 vout1 n5 n9 vss ${nmos} ${width}
${prefix}21 vout1 n14 vdd vdd ${pmos} ${mir}
G22 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
G24 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 vout1 1p
${prefix}26 vout1 n5 n10 vss ${nmos} ${width}
${prefix}27 vout1 n15 vdd vdd ${pmos} ${mir}
G28 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n15 n15 vdd vdd ${pmos} ${mir}
G30 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 vout1 1p
R32 n5 vout1 10k
.ends gap_ocb_101_05832
