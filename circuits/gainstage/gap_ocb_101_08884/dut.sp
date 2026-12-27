* Analog Circuits SKY130, ocb_sky130_101_08884. See docs/source-audit.md.
.subckt gap_ocb_101_08884 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
${prefix}8 n6 vin1 n10 vss ${nmos} ${width}
${prefix}9 n6 n16 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C13 vin1 n6 1p
${prefix}14 n6 n4 n11 vss ${nmos} ${width}
${prefix}15 n6 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n6 1p
${prefix}20 n7 n6 n12 vss ${nmos} ${width}
${prefix}21 n7 n18 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 n7 1p
${prefix}26 vout1 n6 n13 vss ${nmos} ${width}
${prefix}27 vout1 n19 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n19 n19 vdd vdd ${pmos} ${mir}
G30 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 vout1 1p
R32 n6 vout1 10k
R33 n6 n8 10k
C34 n8 vout1 1p
${prefix}35 vout1 n7 n14 vss ${nmos} ${width}
${prefix}36 vout1 n20 vdd vdd ${pmos} ${mir}
G37 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n20 n20 vdd vdd ${pmos} ${mir}
G39 n20 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_08884
