* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_03164 vdd vin1 vout1 vss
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
R13 n4 n8 10k
C14 n8 n7 1p
${prefix}15 n9 n4 n12 vss ${nmos} ${width}
${prefix}16 n9 n19 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
G19 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n9 n5 n13 vss ${nmos} ${width}
${prefix}21 n9 n20 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n20 n20 vdd vdd ${pmos} ${mir}
G24 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n9 n7 n14 vss ${nmos} ${width}
${prefix}26 n9 n21 vdd vdd ${pmos} ${mir}
G27 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n21 n21 vdd vdd ${pmos} ${mir}
G29 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 vout1 n9 n15 vss ${nmos} ${width}
${prefix}31 vout1 n22 vdd vdd ${pmos} ${mir}
G32 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n22 n22 vdd vdd ${pmos} ${mir}
G34 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 vout1 n9 n16 vss ${nmos} ${width}
${prefix}36 vout1 n23 vdd vdd ${pmos} ${mir}
G37 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n23 n23 vdd vdd ${pmos} ${mir}
G39 n23 vss cur='v(vdd,vss)*vb*10u/vd'
R40 n9 vout1 10k
.ends sky_ocb_101_03164
