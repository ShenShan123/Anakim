* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_08984 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n4 10k
${prefix}8 n5 vin1 n10 vss ${nmos} ${width}
${prefix}9 n5 n17 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n5 n4 n11 vss ${nmos} ${width}
${prefix}14 n5 n18 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n18 n18 vdd vdd ${pmos} ${mir}
G17 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R18 n5 n7 10k
C19 n7 n6 1p
${prefix}20 n8 n5 n12 vss ${nmos} ${width}
${prefix}21 n8 n19 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n19 n19 vdd vdd ${pmos} ${mir}
G24 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 n8 1p
${prefix}26 n8 n6 n13 vss ${nmos} ${width}
${prefix}27 n8 n20 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n20 n20 vdd vdd ${pmos} ${mir}
G30 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 n8 1p
${prefix}32 vout1 n8 n14 vss ${nmos} ${width}
${prefix}33 vout1 n21 vdd vdd ${pmos} ${mir}
G34 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n21 n21 vdd vdd ${pmos} ${mir}
G36 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 vout1 n8 n15 vss ${nmos} ${width}
${prefix}38 vout1 n22 vdd vdd ${pmos} ${mir}
G39 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}40 n22 n22 vdd vdd ${pmos} ${mir}
G41 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C42 n8 vout1 1p
.ends sky_ocb_101_08984
