* Analog Circuits SKY130, ocb_sky130_101_06154. See docs/source-audit.md.
.subckt gap_ocb_101_06154 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n10 vss ${nmos} ${width}
${prefix}8 n5 n16 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n6 1p
R13 n6 n5 10k
R14 n4 n7 10k
C15 n4 n7 1p
${prefix}16 n8 n4 n11 vss ${nmos} ${width}
${prefix}17 n8 n17 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n17 n17 vdd vdd ${pmos} ${mir}
G20 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n8 1p
${prefix}22 n8 n5 n12 vss ${nmos} ${width}
${prefix}23 n8 n18 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 n8 1p
${prefix}28 n8 n7 n13 vss ${nmos} ${width}
${prefix}29 n8 n19 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n19 n19 vdd vdd ${pmos} ${mir}
G32 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 n8 1p
${prefix}34 vout1 n8 n14 vss ${nmos} ${width}
${prefix}35 vout1 n20 vdd vdd ${pmos} ${mir}
G36 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n20 n20 vdd vdd ${pmos} ${mir}
G38 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n8 vout1 1p
R40 n8 vout1 10k
C41 n8 vout1 1p
.ends gap_ocb_101_06154
