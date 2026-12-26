* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05252 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 n4 n10 vss ${nmos} ${width}
${prefix}8 n5 n17 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C12 n4 n6 1p
R13 n6 n5 10k
C14 n4 n7 1p
${prefix}15 n8 n4 n11 vss ${nmos} ${width}
${prefix}16 n8 n18 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
G19 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n8 n5 n12 vss ${nmos} ${width}
${prefix}21 n8 n19 vdd vdd ${pmos} ${mir}
G22 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n19 n19 vdd vdd ${pmos} ${mir}
G24 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n8 n7 n13 vss ${nmos} ${width}
${prefix}26 n8 n20 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n20 n20 vdd vdd ${pmos} ${mir}
G29 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 vout1 n8 n14 vss ${nmos} ${width}
${prefix}31 vout1 n21 vdd vdd ${pmos} ${mir}
G32 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n21 n21 vdd vdd ${pmos} ${mir}
G34 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C35 n8 vout1 1p
${prefix}36 vout1 n8 n15 vss ${nmos} ${width}
${prefix}37 vout1 n22 vdd vdd ${pmos} ${mir}
G38 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n22 n22 vdd vdd ${pmos} ${mir}
G40 n22 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_05252
