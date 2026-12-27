* Analog Circuits SKY130, ocb_sky130_101_04592. See docs/source-audit.md.
.subckt gap_ocb_101_04592 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n9 vss ${nmos} ${width}
${prefix}7 n5 n15 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
G10 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R11 n4 n5 10k
${prefix}12 n6 n4 n10 vss ${nmos} ${width}
${prefix}13 n6 n16 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
G16 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n6 n5 n11 vss ${nmos} ${width}
${prefix}18 n6 n17 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n17 n17 vdd vdd ${pmos} ${mir}
G21 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 vout1 n6 n12 vss ${nmos} ${width}
${prefix}23 vout1 n18 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 vout1 1p
${prefix}28 vout1 n6 n13 vss ${nmos} ${width}
${prefix}29 vout1 n19 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n19 n19 vdd vdd ${pmos} ${mir}
G32 n19 vss cur='v(vdd,vss)*vb*10u/vd'
R33 n6 vout1 10k
R34 n6 n7 10k
C35 n7 vout1 1p
.ends gap_ocb_101_04592
