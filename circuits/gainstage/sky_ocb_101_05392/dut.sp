* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05392 vdd vin1 vout1 vss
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
C12 vin1 n5 1p
${prefix}13 n5 n4 n10 vss ${nmos} ${width}
${prefix}14 n5 n17 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
G17 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 n5 1p
R19 n5 n6 10k
C20 n5 n6 1p
${prefix}21 n7 n5 n11 vss ${nmos} ${width}
${prefix}22 n7 n18 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
G25 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n7 1p
${prefix}27 n7 n6 n12 vss ${nmos} ${width}
${prefix}28 n7 n19 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n19 n19 vdd vdd ${pmos} ${mir}
G31 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n6 n7 1p
${prefix}33 vout1 n7 n13 vss ${nmos} ${width}
${prefix}34 vout1 n20 vdd vdd ${pmos} ${mir}
G35 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n20 n20 vdd vdd ${pmos} ${mir}
G37 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n7 vout1 1p
${prefix}39 vout1 n7 n14 vss ${nmos} ${width}
${prefix}40 vout1 n21 vdd vdd ${pmos} ${mir}
G41 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}42 n21 n21 vdd vdd ${pmos} ${mir}
G43 n21 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_05392
