* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_02128 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n10 vss ${nmos} ${width}
${prefix}8 n5 n17 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
${prefix}13 n5 n4 n11 vss ${nmos} ${width}
${prefix}14 n5 n18 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n18 n18 vdd vdd ${pmos} ${mir}
G17 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 n5 1p
R19 n5 n7 10k
C20 n7 n6 1p
${prefix}21 n8 n5 n12 vss ${nmos} ${width}
${prefix}22 n8 n19 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n8 1p
${prefix}27 n8 n6 n13 vss ${nmos} ${width}
${prefix}28 n8 n20 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n20 n20 vdd vdd ${pmos} ${mir}
G31 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n6 n8 1p
${prefix}33 vout1 n8 n14 vss ${nmos} ${width}
${prefix}34 vout1 n21 vdd vdd ${pmos} ${mir}
G35 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n21 n21 vdd vdd ${pmos} ${mir}
G37 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n8 vout1 1p
${prefix}39 vout1 n8 n15 vss ${nmos} ${width}
${prefix}40 vout1 n22 vdd vdd ${pmos} ${mir}
G41 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}42 n22 n22 vdd vdd ${pmos} ${mir}
G43 n22 vss cur='v(vdd,vss)*vb*10u/vd'
R44 n8 vout1 10k
.ends sky_ocb_101_02128
