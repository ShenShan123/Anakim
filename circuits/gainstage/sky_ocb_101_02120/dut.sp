* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_02120 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n9 vss ${nmos} ${width}
${prefix}8 n5 n16 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R12 vin1 n5 10k
C13 vin1 n6 1p
${prefix}14 vout1 n4 n10 vss ${nmos} ${width}
${prefix}15 vout1 n17 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R19 n4 vout1 10k
${prefix}20 n7 n4 n11 vss ${nmos} ${width}
${prefix}21 n7 n18 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n4 n7 1p
${prefix}26 n7 n5 n12 vss ${nmos} ${width}
${prefix}27 n7 n19 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n19 n19 vdd vdd ${pmos} ${mir}
G30 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 n7 1p
${prefix}32 n7 n6 n13 vss ${nmos} ${width}
${prefix}33 n7 n20 vdd vdd ${pmos} ${mir}
G34 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n20 n20 vdd vdd ${pmos} ${mir}
G36 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n6 n7 1p
${prefix}38 vout1 n7 n14 vss ${nmos} ${width}
${prefix}39 vout1 n21 vdd vdd ${pmos} ${mir}
G40 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n21 n21 vdd vdd ${pmos} ${mir}
G42 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n7 vout1 1p
.ends sky_ocb_101_02120
