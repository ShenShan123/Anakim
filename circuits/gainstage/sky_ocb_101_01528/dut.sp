* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01528 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
R8 vin1 n7 10k
C9 n7 n6 1p
${prefix}10 n8 vin1 n11 vss ${nmos} ${width}
${prefix}11 n8 n18 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
G14 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n9 n4 n12 vss ${nmos} ${width}
${prefix}16 n9 n19 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
G19 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n9 1p
${prefix}21 n8 n6 n13 vss ${nmos} ${width}
${prefix}22 n8 n20 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n20 n20 vdd vdd ${pmos} ${mir}
G25 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n9 n8 n14 vss ${nmos} ${width}
${prefix}27 n9 n21 vdd vdd ${pmos} ${mir}
G28 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n21 n21 vdd vdd ${pmos} ${mir}
G30 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n8 n9 1p
${prefix}32 vout1 n8 n15 vss ${nmos} ${width}
${prefix}33 vout1 n22 vdd vdd ${pmos} ${mir}
G34 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n22 n22 vdd vdd ${pmos} ${mir}
G36 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n8 vout1 1p
R38 n8 vout1 10k
${prefix}39 vout1 n9 n16 vss ${nmos} ${width}
${prefix}40 vout1 n23 vdd vdd ${pmos} ${mir}
G41 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}42 n23 n23 vdd vdd ${pmos} ${mir}
G43 n23 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_01528
