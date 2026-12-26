* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_00648 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n4 10k
R8 vin1 n6 10k
C9 n6 n5 1p
${prefix}10 n7 vin1 n10 vss ${nmos} ${width}
${prefix}11 n7 n17 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
G14 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n7 1p
${prefix}16 n7 n4 n11 vss ${nmos} ${width}
${prefix}17 n7 n18 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
G20 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 n7 1p
${prefix}22 n7 n5 n12 vss ${nmos} ${width}
${prefix}23 n7 n19 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n19 n19 vdd vdd ${pmos} ${mir}
G26 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 n7 1p
${prefix}28 n8 n7 n13 vss ${nmos} ${width}
${prefix}29 n8 n20 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n20 n20 vdd vdd ${pmos} ${mir}
G32 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 n8 1p
${prefix}34 vout1 n7 n14 vss ${nmos} ${width}
${prefix}35 vout1 n21 vdd vdd ${pmos} ${mir}
G36 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n21 n21 vdd vdd ${pmos} ${mir}
G38 n21 vss cur='v(vdd,vss)*vb*10u/vd'
R39 n7 vout1 10k
${prefix}40 vout1 n8 n15 vss ${nmos} ${width}
${prefix}41 vout1 n22 vdd vdd ${pmos} ${mir}
G42 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}43 n22 n22 vdd vdd ${pmos} ${mir}
G44 n22 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_00648
