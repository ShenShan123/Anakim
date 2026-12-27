* Analog Circuits SKY130, ocb_sky130_101_03144. See docs/source-audit.md.
.subckt gap_ocb_101_03144 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}8 vout1 n14 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 vout1 1p
R13 vin1 vout1 10k
R14 vin1 n6 10k
C15 n6 n5 1p
${prefix}16 n7 n4 n10 vss ${nmos} ${width}
${prefix}17 n7 n15 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
G20 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n7 n5 n11 vss ${nmos} ${width}
${prefix}22 n7 n16 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n7 n12 vss ${nmos} ${width}
${prefix}27 vout1 n17 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n17 n17 vdd vdd ${pmos} ${mir}
G30 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n7 vout1 1p
.ends gap_ocb_101_03144
