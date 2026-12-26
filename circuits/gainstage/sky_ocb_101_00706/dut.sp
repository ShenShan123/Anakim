* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_00706 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
${prefix}7 n6 vin1 n10 vss ${nmos} ${width}
${prefix}8 n6 n17 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n7 n4 n11 vss ${nmos} ${width}
${prefix}13 n7 n18 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
G16 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n6 n5 n12 vss ${nmos} ${width}
${prefix}18 n6 n19 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n19 n19 vdd vdd ${pmos} ${mir}
G21 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n7 n6 n13 vss ${nmos} ${width}
${prefix}23 n7 n20 vdd vdd ${pmos} ${mir}
G24 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n20 n20 vdd vdd ${pmos} ${mir}
G26 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n7 n14 vss ${nmos} ${width}
${prefix}28 vout1 n21 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n21 n21 vdd vdd ${pmos} ${mir}
G31 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n7 n15 vss ${nmos} ${width}
${prefix}33 vout1 n22 vdd vdd ${pmos} ${mir}
G34 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n22 n22 vdd vdd ${pmos} ${mir}
G36 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n7 n8 1p
R38 n8 vout1 10k
.ends sky_ocb_101_00706
