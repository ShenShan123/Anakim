* Analog Circuits SKY130, ocb_sky130_101_09156. See docs/source-audit.md.
.subckt gap_ocb_101_09156 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 vin1 n5 1p
C8 vin1 n6 1p
${prefix}9 vout1 n4 n9 vss ${nmos} ${width}
${prefix}10 vout1 n15 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 vout1 1p
R15 n4 vout1 10k
${prefix}16 n7 n4 n10 vss ${nmos} ${width}
${prefix}17 n7 n16 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n7 n5 n11 vss ${nmos} ${width}
${prefix}22 n7 n17 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n7 n6 n12 vss ${nmos} ${width}
${prefix}27 n7 n18 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n18 n18 vdd vdd ${pmos} ${mir}
G30 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 vout1 n7 n13 vss ${nmos} ${width}
${prefix}32 vout1 n19 vdd vdd ${pmos} ${mir}
G33 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n19 n19 vdd vdd ${pmos} ${mir}
G35 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n7 vout1 1p
.ends gap_ocb_101_09156
