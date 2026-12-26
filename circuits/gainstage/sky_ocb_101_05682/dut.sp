* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05682 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
${prefix}8 n7 vin1 n11 vss ${nmos} ${width}
${prefix}9 n7 n18 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n18 n18 vdd vdd ${pmos} ${mir}
G12 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C13 vin1 n7 1p
${prefix}14 n7 n4 n12 vss ${nmos} ${width}
${prefix}15 n7 n19 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n19 n19 vdd vdd ${pmos} ${mir}
G18 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n7 1p
${prefix}20 n8 n5 n13 vss ${nmos} ${width}
${prefix}21 n8 n20 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n20 n20 vdd vdd ${pmos} ${mir}
G24 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 n8 1p
${prefix}26 n8 n7 n14 vss ${nmos} ${width}
${prefix}27 n8 n21 vdd vdd ${pmos} ${mir}
G28 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n21 n21 vdd vdd ${pmos} ${mir}
G30 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n7 n8 1p
${prefix}32 vout1 n8 n15 vss ${nmos} ${width}
${prefix}33 vout1 n22 vdd vdd ${pmos} ${mir}
G34 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n22 n22 vdd vdd ${pmos} ${mir}
G36 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n8 vout1 1p
${prefix}38 vout1 n8 n16 vss ${nmos} ${width}
${prefix}39 vout1 n23 vdd vdd ${pmos} ${mir}
G40 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n23 n23 vdd vdd ${pmos} ${mir}
G42 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n8 n9 1p
R44 n9 vout1 10k
.ends sky_ocb_101_05682
