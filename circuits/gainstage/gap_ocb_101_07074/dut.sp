* Analog Circuits SKY130, ocb_sky130_101_07074. See docs/source-audit.md.
.subckt gap_ocb_101_07074 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}2 vout1 n12 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 vout1 1p
R7 vin1 vout1 10k
R8 vin1 n5 10k
C9 n5 n4 1p
${prefix}10 n6 vin1 n8 vss ${nmos} ${width}
${prefix}11 n6 n13 vdd vdd ${pmos} ${mir}
G12 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n13 n13 vdd vdd ${pmos} ${mir}
G14 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n6 1p
${prefix}16 n6 n4 n9 vss ${nmos} ${width}
${prefix}17 n6 n14 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
G20 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n6 1p
${prefix}22 vout1 n6 n10 vss ${nmos} ${width}
${prefix}23 vout1 n15 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n15 n15 vdd vdd ${pmos} ${mir}
G26 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 vout1 1p
${prefix}28 vout1 n6 n11 vss ${nmos} ${width}
${prefix}29 vout1 n16 vdd vdd ${pmos} ${mir}
G30 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n16 n16 vdd vdd ${pmos} ${mir}
G32 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n6 vout1 1p
R34 n6 vout1 10k
.ends gap_ocb_101_07074
