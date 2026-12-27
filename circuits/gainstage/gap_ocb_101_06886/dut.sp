* Analog Circuits SKY130, ocb_sky130_101_06886. See docs/source-audit.md.
.subckt gap_ocb_101_06886 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 n5 vout1 1p
${prefix}9 n6 n4 n10 vss ${nmos} ${width}
${prefix}10 n6 n15 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n7 1p
R15 n7 n6 10k
${prefix}16 n8 n4 n11 vss ${nmos} ${width}
${prefix}17 n8 n16 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n8 1p
${prefix}22 n8 n6 n12 vss ${nmos} ${width}
${prefix}23 n8 n17 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n8 1p
${prefix}28 vout1 n8 n13 vss ${nmos} ${width}
${prefix}29 vout1 n18 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
G32 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n8 vout1 1p
.ends gap_ocb_101_06886
