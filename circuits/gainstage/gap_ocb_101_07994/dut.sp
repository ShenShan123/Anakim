* Analog Circuits SKY130, ocb_sky130_101_07994. See docs/source-audit.md.
.subckt gap_ocb_101_07994 vdd vin1 vout1 vss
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
${prefix}11 n5 n4 n8 vss ${nmos} ${width}
${prefix}12 n5 n13 vdd vdd ${pmos} ${mir}
G13 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
G15 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 vout1 n4 n9 vss ${nmos} ${width}
${prefix}17 vout1 n14 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
G20 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R21 n4 vout1 10k
${prefix}22 vout1 n5 n10 vss ${nmos} ${width}
${prefix}23 vout1 n15 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n15 n15 vdd vdd ${pmos} ${mir}
G26 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 vout1 1p
R28 n5 vout1 10k
C29 n5 vout1 1p
.ends gap_ocb_101_07994
