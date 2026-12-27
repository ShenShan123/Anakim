* Analog Circuits SKY130, ocb_sky130_101_02420. See docs/source-audit.md.
.subckt gap_ocb_101_02420 vdd vin1 vout1 vss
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
${prefix}11 vout1 n5 n10 vss ${nmos} ${width}
${prefix}12 vout1 n15 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
G15 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 vout1 n5 n11 vss ${nmos} ${width}
${prefix}17 vout1 n16 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n6 1p
R22 n6 vout1 10k
${prefix}23 vout1 n5 n12 vss ${nmos} ${width}
${prefix}24 vout1 n17 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 vout1 1p
R29 n5 vout1 10k
R30 n5 n7 10k
C31 n7 vout1 1p
.ends gap_ocb_101_02420
