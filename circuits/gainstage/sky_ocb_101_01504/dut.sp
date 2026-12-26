* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01504 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n16 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n16 n16 vdd vdd ${pmos} ${mir}
G5 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n10 vss ${nmos} ${width}
${prefix}7 n5 n17 vdd vdd ${pmos} ${mir}
G8 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n17 n17 vdd vdd ${pmos} ${mir}
G10 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 n6 1p
R12 n6 n5 10k
C13 vin1 n7 1p
${prefix}14 n8 n4 n11 vss ${nmos} ${width}
${prefix}15 n8 n18 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n18 n18 vdd vdd ${pmos} ${mir}
G18 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n8 n5 n12 vss ${nmos} ${width}
${prefix}20 n8 n19 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n19 n19 vdd vdd ${pmos} ${mir}
G23 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n8 n7 n13 vss ${nmos} ${width}
${prefix}25 n8 n20 vdd vdd ${pmos} ${mir}
G26 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n20 n20 vdd vdd ${pmos} ${mir}
G28 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 vout1 n8 n14 vss ${nmos} ${width}
${prefix}30 vout1 n21 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n21 n21 vdd vdd ${pmos} ${mir}
G33 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n8 vout1 1p
${prefix}35 vout1 n8 n15 vss ${nmos} ${width}
${prefix}36 vout1 n22 vdd vdd ${pmos} ${mir}
G37 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n22 n22 vdd vdd ${pmos} ${mir}
G39 n22 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_01504
