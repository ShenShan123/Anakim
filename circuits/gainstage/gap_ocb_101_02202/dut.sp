* Analog Circuits SKY130, ocb_sky130_101_02202. See docs/source-audit.md.
.subckt gap_ocb_101_02202 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n8 vss ${nmos} ${width}
${prefix}8 n5 n14 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
R13 vin1 n5 10k
R14 vin1 vout1 10k
C15 vin1 vout1 1p
${prefix}16 n6 n4 n9 vss ${nmos} ${width}
${prefix}17 n6 n15 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
G20 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n6 1p
${prefix}22 n6 n5 n10 vss ${nmos} ${width}
${prefix}23 n6 n16 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 n6 1p
${prefix}28 vout1 n6 n11 vss ${nmos} ${width}
${prefix}29 vout1 n17 vdd vdd ${pmos} ${mir}
G30 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
G32 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n6 vout1 1p
${prefix}34 vout1 n6 n12 vss ${nmos} ${width}
${prefix}35 vout1 n18 vdd vdd ${pmos} ${mir}
G36 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n18 n18 vdd vdd ${pmos} ${mir}
G38 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n6 vout1 1p
.ends gap_ocb_101_02202
