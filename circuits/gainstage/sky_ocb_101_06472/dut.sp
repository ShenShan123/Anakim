* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_06472 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
${prefix}7 n6 vin1 n10 vss ${nmos} ${width}
${prefix}8 n6 n17 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n6 1p
${prefix}13 n6 n4 n11 vss ${nmos} ${width}
${prefix}14 n6 n18 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n18 n18 vdd vdd ${pmos} ${mir}
G17 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n4 n6 1p
${prefix}19 n7 n5 n12 vss ${nmos} ${width}
${prefix}20 n7 n19 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n19 n19 vdd vdd ${pmos} ${mir}
G23 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 n7 1p
${prefix}25 n7 n6 n13 vss ${nmos} ${width}
${prefix}26 n7 n20 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n20 n20 vdd vdd ${pmos} ${mir}
G29 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n6 n7 1p
${prefix}31 vout1 n6 n14 vss ${nmos} ${width}
${prefix}32 vout1 n21 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
G35 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n6 n8 1p
R37 n8 vout1 10k
${prefix}38 vout1 n7 n15 vss ${nmos} ${width}
${prefix}39 vout1 n22 vdd vdd ${pmos} ${mir}
G40 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n22 n22 vdd vdd ${pmos} ${mir}
G42 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n7 vout1 1p
.ends sky_ocb_101_06472
