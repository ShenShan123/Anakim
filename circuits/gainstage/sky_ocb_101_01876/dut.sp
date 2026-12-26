* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01876 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n11 vss ${nmos} ${width}
${prefix}7 n5 n18 vdd vdd ${pmos} ${mir}
G8 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n18 n18 vdd vdd ${pmos} ${mir}
G10 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C11 n4 n5 1p
R12 n4 n7 10k
C13 n7 n6 1p
${prefix}14 n8 n4 n12 vss ${nmos} ${width}
${prefix}15 n8 n19 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n19 n19 vdd vdd ${pmos} ${mir}
G18 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n8 1p
${prefix}20 n8 n5 n13 vss ${nmos} ${width}
${prefix}21 n8 n20 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n20 n20 vdd vdd ${pmos} ${mir}
G24 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 n8 1p
${prefix}26 n8 n6 n14 vss ${nmos} ${width}
${prefix}27 n8 n21 vdd vdd ${pmos} ${mir}
G28 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n21 n21 vdd vdd ${pmos} ${mir}
G30 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 n8 1p
${prefix}32 vout1 n8 n15 vss ${nmos} ${width}
${prefix}33 vout1 n22 vdd vdd ${pmos} ${mir}
G34 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n22 n22 vdd vdd ${pmos} ${mir}
G36 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 vout1 n8 n16 vss ${nmos} ${width}
${prefix}38 vout1 n23 vdd vdd ${pmos} ${mir}
G39 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}40 n23 n23 vdd vdd ${pmos} ${mir}
G41 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C42 n8 n9 1p
R43 n9 vout1 10k
.ends sky_ocb_101_01876
