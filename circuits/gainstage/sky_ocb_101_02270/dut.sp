* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_02270 vdd vin1 vout1 vss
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
${prefix}13 n7 n4 n12 vss ${nmos} ${width}
${prefix}14 n7 n19 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n19 n19 vdd vdd ${pmos} ${mir}
G17 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n8 n5 n13 vss ${nmos} ${width}
${prefix}19 n8 n20 vdd vdd ${pmos} ${mir}
G20 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n20 n20 vdd vdd ${pmos} ${mir}
G22 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n8 n7 n14 vss ${nmos} ${width}
${prefix}24 n8 n21 vdd vdd ${pmos} ${mir}
G25 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n21 n21 vdd vdd ${pmos} ${mir}
G27 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 vout1 n8 n15 vss ${nmos} ${width}
${prefix}29 vout1 n22 vdd vdd ${pmos} ${mir}
G30 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n22 n22 vdd vdd ${pmos} ${mir}
G32 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 vout1 n8 n16 vss ${nmos} ${width}
${prefix}34 vout1 n23 vdd vdd ${pmos} ${mir}
G35 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n23 n23 vdd vdd ${pmos} ${mir}
G37 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n8 n9 1p
R39 n9 vout1 10k
.ends sky_ocb_101_02270
