* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_02828 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n4 10k
R7 vin1 n6 10k
C8 n6 n5 1p
${prefix}9 n7 vin1 n11 vss ${nmos} ${width}
${prefix}10 n7 n18 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n18 n18 vdd vdd ${pmos} ${mir}
G13 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n7 1p
${prefix}15 n7 n4 n12 vss ${nmos} ${width}
${prefix}16 n7 n19 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
G19 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n7 1p
${prefix}21 n8 n5 n13 vss ${nmos} ${width}
${prefix}22 n8 n20 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n20 n20 vdd vdd ${pmos} ${mir}
G25 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n8 1p
${prefix}27 n8 n7 n14 vss ${nmos} ${width}
${prefix}28 n8 n21 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n21 n21 vdd vdd ${pmos} ${mir}
G31 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 n8 1p
${prefix}33 vout1 n7 n15 vss ${nmos} ${width}
${prefix}34 vout1 n22 vdd vdd ${pmos} ${mir}
G35 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n22 n22 vdd vdd ${pmos} ${mir}
G37 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n7 n9 1p
R39 n9 vout1 10k
${prefix}40 vout1 n8 n16 vss ${nmos} ${width}
${prefix}41 vout1 n23 vdd vdd ${pmos} ${mir}
G42 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}43 n23 n23 vdd vdd ${pmos} ${mir}
G44 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C45 n8 vout1 1p
.ends sky_ocb_101_02828
