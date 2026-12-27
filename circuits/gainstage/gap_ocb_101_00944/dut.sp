* Analog Circuits SKY130, ocb_sky130_101_00944. See docs/source-audit.md.
.subckt gap_ocb_101_00944 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n4 10k
${prefix}8 n5 vin1 n9 vss ${nmos} ${width}
${prefix}9 n5 n15 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n5 n4 n10 vss ${nmos} ${width}
${prefix}14 n5 n16 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n16 n16 vdd vdd ${pmos} ${mir}
G17 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n6 n5 n11 vss ${nmos} ${width}
${prefix}19 n6 n17 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n17 n17 vdd vdd ${pmos} ${mir}
G22 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n5 n6 1p
${prefix}24 vout1 n5 n12 vss ${nmos} ${width}
${prefix}25 vout1 n18 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n18 n18 vdd vdd ${pmos} ${mir}
G28 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n5 n7 1p
R30 n7 vout1 10k
${prefix}31 vout1 n6 n13 vss ${nmos} ${width}
${prefix}32 vout1 n19 vdd vdd ${pmos} ${mir}
G33 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n19 n19 vdd vdd ${pmos} ${mir}
G35 n19 vss cur='v(vdd,vss)*vb*10u/vd'
R36 n6 vout1 10k
C37 n6 vout1 1p
.ends gap_ocb_101_00944
