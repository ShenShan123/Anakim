* Analog Circuits SKY130, ocb_sky130_101_08140. See docs/source-audit.md.
.subckt gap_ocb_101_08140 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n9 vss ${nmos} ${width}
${prefix}7 n5 n13 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
G10 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 vout1 n5 n10 vss ${nmos} ${width}
${prefix}12 vout1 n14 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n14 n14 vdd vdd ${pmos} ${mir}
G15 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R16 n5 n6 10k
C17 n6 vout1 1p
${prefix}18 vout1 n5 n11 vss ${nmos} ${width}
${prefix}19 vout1 n15 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
G22 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 n7 1p
R24 n7 vout1 10k
.ends gap_ocb_101_08140
