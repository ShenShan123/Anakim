* Analog Circuits SKY130, ocb_sky130_101_07686. See docs/source-audit.md.
.subckt gap_ocb_101_07686 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}8 vout1 n15 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n15 n15 vdd vdd ${pmos} ${mir}
G11 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
R13 n5 vout1 10k
${prefix}14 vout1 n4 n10 vss ${nmos} ${width}
${prefix}15 vout1 n16 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
G18 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R19 n4 vout1 10k
R20 n4 n6 10k
C21 n4 n6 1p
${prefix}22 n7 n4 n11 vss ${nmos} ${width}
${prefix}23 n7 n17 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n4 n7 1p
${prefix}28 n7 n6 n12 vss ${nmos} ${width}
${prefix}29 n7 n18 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
G32 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n6 n7 1p
${prefix}34 vout1 n7 n13 vss ${nmos} ${width}
${prefix}35 vout1 n19 vdd vdd ${pmos} ${mir}
G36 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n19 n19 vdd vdd ${pmos} ${mir}
G38 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n7 vout1 1p
.ends gap_ocb_101_07686
