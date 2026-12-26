* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_06676 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 vin1 n5 1p
${prefix}8 n6 n4 n10 vss ${nmos} ${width}
${prefix}9 n6 n17 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n6 1p
${prefix}14 n7 n4 n11 vss ${nmos} ${width}
${prefix}15 n7 n18 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n18 n18 vdd vdd ${pmos} ${mir}
G18 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n7 n5 n12 vss ${nmos} ${width}
${prefix}20 n7 n19 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n19 n19 vdd vdd ${pmos} ${mir}
G23 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n7 n6 n13 vss ${nmos} ${width}
${prefix}25 n7 n20 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n20 n20 vdd vdd ${pmos} ${mir}
G28 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 vout1 n7 n14 vss ${nmos} ${width}
${prefix}30 vout1 n21 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n21 n21 vdd vdd ${pmos} ${mir}
G33 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n7 vout1 1p
${prefix}35 vout1 n7 n15 vss ${nmos} ${width}
${prefix}36 vout1 n22 vdd vdd ${pmos} ${mir}
G37 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n22 n22 vdd vdd ${pmos} ${mir}
G39 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C40 n7 n8 1p
R41 n8 vout1 10k
.ends sky_ocb_101_06676
