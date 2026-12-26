* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_00294 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
${prefix}7 n6 vin1 n9 vss ${nmos} ${width}
${prefix}8 n6 n16 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n7 n4 n10 vss ${nmos} ${width}
${prefix}13 n7 n17 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
G16 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n4 n7 1p
${prefix}18 n6 n5 n11 vss ${nmos} ${width}
${prefix}19 n6 n18 vdd vdd ${pmos} ${mir}
G20 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n18 n18 vdd vdd ${pmos} ${mir}
G22 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n7 n6 n12 vss ${nmos} ${width}
${prefix}24 n7 n19 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n19 n19 vdd vdd ${pmos} ${mir}
G27 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n6 n7 1p
${prefix}29 vout1 n7 n13 vss ${nmos} ${width}
${prefix}30 vout1 n20 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
G33 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 vout1 n7 n14 vss ${nmos} ${width}
${prefix}35 vout1 n21 vdd vdd ${pmos} ${mir}
G36 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n21 n21 vdd vdd ${pmos} ${mir}
G38 n21 vss cur='v(vdd,vss)*vb*10u/vd'
R39 n7 vout1 10k
.ends sky_ocb_101_00294
