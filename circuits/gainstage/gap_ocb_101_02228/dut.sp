* Analog Circuits SKY130, ocb_sky130_101_02228. See docs/source-audit.md.
.subckt gap_ocb_101_02228 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 n4 n8 vss ${nmos} ${width}
${prefix}8 vout1 n14 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C12 n4 vout1 1p
R13 n4 n5 10k
${prefix}14 n6 n4 n9 vss ${nmos} ${width}
${prefix}15 n6 n15 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n6 n5 n10 vss ${nmos} ${width}
${prefix}20 n6 n16 vdd vdd ${pmos} ${mir}
G21 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n16 n16 vdd vdd ${pmos} ${mir}
G23 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 vout1 n6 n11 vss ${nmos} ${width}
${prefix}25 vout1 n17 vdd vdd ${pmos} ${mir}
G26 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n17 n17 vdd vdd ${pmos} ${mir}
G28 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n6 vout1 1p
${prefix}30 vout1 n6 n12 vss ${nmos} ${width}
${prefix}31 vout1 n18 vdd vdd ${pmos} ${mir}
G32 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n18 n18 vdd vdd ${pmos} ${mir}
G34 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n6 vout1 1p
R36 n6 vout1 10k
.ends gap_ocb_101_02228
