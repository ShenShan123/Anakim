* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01228 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n11 vss ${nmos} ${width}
${prefix}7 n5 n18 vdd vdd ${pmos} ${mir}
G8 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n18 n18 vdd vdd ${pmos} ${mir}
G10 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 n6 1p
R12 n6 n5 10k
R13 vin1 n8 10k
C14 n8 n7 1p
${prefix}15 n9 n4 n12 vss ${nmos} ${width}
${prefix}16 n9 n19 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
G19 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n9 1p
${prefix}21 n9 n5 n13 vss ${nmos} ${width}
${prefix}22 n9 n20 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n20 n20 vdd vdd ${pmos} ${mir}
G25 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n9 1p
${prefix}27 n9 n7 n14 vss ${nmos} ${width}
${prefix}28 n9 n21 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n21 n21 vdd vdd ${pmos} ${mir}
G31 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 n9 1p
${prefix}33 vout1 n9 n15 vss ${nmos} ${width}
${prefix}34 vout1 n22 vdd vdd ${pmos} ${mir}
G35 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n22 n22 vdd vdd ${pmos} ${mir}
G37 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n9 vout1 1p
${prefix}39 vout1 n9 n16 vss ${nmos} ${width}
${prefix}40 vout1 n23 vdd vdd ${pmos} ${mir}
G41 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}42 n23 n23 vdd vdd ${pmos} ${mir}
G43 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C44 n9 vout1 1p
.ends sky_ocb_101_01228
