* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_00812 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n4 10k
R7 vin1 n6 10k
C8 n6 n5 1p
${prefix}9 n7 vin1 n11 vss ${nmos} ${width}
${prefix}10 n7 n18 vdd vdd ${pmos} ${mir}
G11 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n18 n18 vdd vdd ${pmos} ${mir}
G13 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n4 n12 vss ${nmos} ${width}
${prefix}15 n7 n19 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n19 n19 vdd vdd ${pmos} ${mir}
G18 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n8 n5 n13 vss ${nmos} ${width}
${prefix}20 n8 n20 vdd vdd ${pmos} ${mir}
G21 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n20 n20 vdd vdd ${pmos} ${mir}
G23 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n8 n7 n14 vss ${nmos} ${width}
${prefix}25 n8 n21 vdd vdd ${pmos} ${mir}
G26 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n21 n21 vdd vdd ${pmos} ${mir}
G28 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 vout1 n8 n15 vss ${nmos} ${width}
${prefix}30 vout1 n22 vdd vdd ${pmos} ${mir}
G31 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n22 n22 vdd vdd ${pmos} ${mir}
G33 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n8 vout1 1p
${prefix}35 vout1 n8 n16 vss ${nmos} ${width}
${prefix}36 vout1 n23 vdd vdd ${pmos} ${mir}
G37 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n23 n23 vdd vdd ${pmos} ${mir}
G39 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C40 n8 n9 1p
R41 n9 vout1 10k
.ends sky_ocb_101_00812
