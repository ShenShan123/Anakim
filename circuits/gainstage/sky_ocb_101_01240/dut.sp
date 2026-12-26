* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01240 vdd vin1 vout1 vss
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
C11 n4 n6 1p
R12 n6 n5 10k
${prefix}13 vout1 n4 n12 vss ${nmos} ${width}
${prefix}14 vout1 n19 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n19 n19 vdd vdd ${pmos} ${mir}
G17 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 vout1 1p
R19 n4 vout1 10k
R20 n4 n8 10k
C21 n8 n7 1p
${prefix}22 n9 n4 n13 vss ${nmos} ${width}
${prefix}23 n9 n20 vdd vdd ${pmos} ${mir}
G24 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n20 n20 vdd vdd ${pmos} ${mir}
G26 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n4 n9 1p
${prefix}28 n9 n5 n14 vss ${nmos} ${width}
${prefix}29 n9 n21 vdd vdd ${pmos} ${mir}
G30 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n21 n21 vdd vdd ${pmos} ${mir}
G32 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n5 n9 1p
${prefix}34 n9 n7 n15 vss ${nmos} ${width}
${prefix}35 n9 n22 vdd vdd ${pmos} ${mir}
G36 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n22 n22 vdd vdd ${pmos} ${mir}
G38 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n7 n9 1p
${prefix}40 vout1 n9 n16 vss ${nmos} ${width}
${prefix}41 vout1 n23 vdd vdd ${pmos} ${mir}
G42 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}43 n23 n23 vdd vdd ${pmos} ${mir}
G44 n23 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_01240
