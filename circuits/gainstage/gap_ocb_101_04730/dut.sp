* Analog Circuits SKY130, ocb_sky130_101_04730. See docs/source-audit.md.
.subckt gap_ocb_101_04730 vdd vin1 vout1 vss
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
${prefix}12 vout1 n4 n10 vss ${nmos} ${width}
${prefix}13 vout1 n15 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
G16 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 vout1 1p
R18 n4 vout1 10k
R19 n4 n6 10k
C20 n6 vout1 1p
${prefix}21 vout1 n5 n11 vss ${nmos} ${width}
${prefix}22 vout1 n16 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n5 n12 vss ${nmos} ${width}
${prefix}27 vout1 n17 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n17 n17 vdd vdd ${pmos} ${mir}
G30 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 n7 1p
R32 n7 vout1 10k
.ends gap_ocb_101_04730
