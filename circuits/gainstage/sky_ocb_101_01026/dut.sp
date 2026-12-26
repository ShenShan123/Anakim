* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01026 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n11 vss ${nmos} ${width}
${prefix}8 n5 n18 vdd vdd ${pmos} ${mir}
G9 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n18 n18 vdd vdd ${pmos} ${mir}
G11 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
${prefix}13 n5 n4 n12 vss ${nmos} ${width}
${prefix}14 n5 n19 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n19 n19 vdd vdd ${pmos} ${mir}
G17 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 n5 1p
${prefix}19 vout1 n5 n13 vss ${nmos} ${width}
${prefix}20 vout1 n20 vdd vdd ${pmos} ${mir}
G21 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n20 n20 vdd vdd ${pmos} ${mir}
G23 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 n6 1p
R25 n6 vout1 10k
R26 n5 n8 10k
C27 n8 n7 1p
${prefix}28 n9 n5 n14 vss ${nmos} ${width}
${prefix}29 n9 n21 vdd vdd ${pmos} ${mir}
G30 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n21 n21 vdd vdd ${pmos} ${mir}
G32 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n9 n7 n15 vss ${nmos} ${width}
${prefix}34 n9 n22 vdd vdd ${pmos} ${mir}
G35 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n22 n22 vdd vdd ${pmos} ${mir}
G37 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 vout1 n9 n16 vss ${nmos} ${width}
${prefix}39 vout1 n23 vdd vdd ${pmos} ${mir}
G40 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n23 n23 vdd vdd ${pmos} ${mir}
G42 n23 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_01026
