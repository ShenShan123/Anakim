* Analog Circuits SKY130, ocb_sky130_101_04358. See docs/source-audit.md.
.subckt gap_ocb_101_04358 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n8 vss ${nmos} ${width}
${prefix}7 n5 n14 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
G10 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n5 n4 n9 vss ${nmos} ${width}
${prefix}12 n5 n15 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
G15 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n6 n5 n10 vss ${nmos} ${width}
${prefix}17 n6 n16 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 vout1 n6 n11 vss ${nmos} ${width}
${prefix}22 vout1 n17 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n6 n12 vss ${nmos} ${width}
${prefix}27 vout1 n18 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n18 n18 vdd vdd ${pmos} ${mir}
G30 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 vout1 1p
R32 n6 vout1 10k
C33 n6 vout1 1p
.ends gap_ocb_101_04358
