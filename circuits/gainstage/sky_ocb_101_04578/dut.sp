* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_04578 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n4 10k
R8 vin1 n6 10k
C9 n6 n5 1p
${prefix}10 n7 vin1 n10 vss ${nmos} ${width}
${prefix}11 n7 n17 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
G14 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n8 n4 n11 vss ${nmos} ${width}
${prefix}16 n8 n18 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
G19 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n8 1p
${prefix}21 n7 n5 n12 vss ${nmos} ${width}
${prefix}22 n7 n19 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n8 n7 n13 vss ${nmos} ${width}
${prefix}27 n8 n20 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n20 n20 vdd vdd ${pmos} ${mir}
G30 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n7 n8 1p
${prefix}32 vout1 n8 n14 vss ${nmos} ${width}
${prefix}33 vout1 n21 vdd vdd ${pmos} ${mir}
G34 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n21 n21 vdd vdd ${pmos} ${mir}
G36 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n8 vout1 1p
${prefix}38 vout1 n8 n15 vss ${nmos} ${width}
${prefix}39 vout1 n22 vdd vdd ${pmos} ${mir}
G40 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n22 n22 vdd vdd ${pmos} ${mir}
G42 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n8 vout1 1p
.ends sky_ocb_101_04578
