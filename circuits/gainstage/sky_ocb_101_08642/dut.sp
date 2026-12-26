* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_08642 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n9 vss ${nmos} ${width}
${prefix}7 n5 n16 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
G10 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n5 n4 n10 vss ${nmos} ${width}
${prefix}12 n5 n17 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n17 n17 vdd vdd ${pmos} ${mir}
G15 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 vout1 n5 n11 vss ${nmos} ${width}
${prefix}17 vout1 n18 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
G20 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 vout1 1p
C22 n5 n6 1p
${prefix}23 n7 n5 n12 vss ${nmos} ${width}
${prefix}24 n7 n19 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n19 n19 vdd vdd ${pmos} ${mir}
G27 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 n7 1p
${prefix}29 n7 n6 n13 vss ${nmos} ${width}
${prefix}30 n7 n20 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
G33 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n6 n7 1p
${prefix}35 vout1 n7 n14 vss ${nmos} ${width}
${prefix}36 vout1 n21 vdd vdd ${pmos} ${mir}
G37 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n21 n21 vdd vdd ${pmos} ${mir}
G39 n21 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_08642
