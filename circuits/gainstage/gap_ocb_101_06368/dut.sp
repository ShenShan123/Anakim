* Analog Circuits SKY130, ocb_sky130_101_06368. See docs/source-audit.md.
.subckt gap_ocb_101_06368 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
G10 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n5 n4 n10 vss ${nmos} ${width}
${prefix}12 n5 n15 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
G15 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R16 n4 n6 10k
C17 n6 vout1 1p
${prefix}18 vout1 n5 n11 vss ${nmos} ${width}
${prefix}19 vout1 n16 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n16 n16 vdd vdd ${pmos} ${mir}
G22 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 vout1 1p
${prefix}24 vout1 n5 n12 vss ${nmos} ${width}
${prefix}25 vout1 n17 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n17 n17 vdd vdd ${pmos} ${mir}
G28 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n5 n7 1p
R30 n7 vout1 10k
.ends gap_ocb_101_06368
