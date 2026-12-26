* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05916 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n4 10k
R7 vin1 n5 10k
C8 vin1 n5 1p
${prefix}9 n6 vin1 n9 vss ${nmos} ${width}
${prefix}10 n6 n16 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n7 n4 n10 vss ${nmos} ${width}
${prefix}15 n7 n17 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n6 n5 n11 vss ${nmos} ${width}
${prefix}20 n6 n18 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n18 n18 vdd vdd ${pmos} ${mir}
G23 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n7 n6 n12 vss ${nmos} ${width}
${prefix}25 n7 n19 vdd vdd ${pmos} ${mir}
G26 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n19 n19 vdd vdd ${pmos} ${mir}
G28 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 vout1 n6 n13 vss ${nmos} ${width}
${prefix}30 vout1 n20 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n20 n20 vdd vdd ${pmos} ${mir}
G33 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n6 vout1 1p
R35 n6 vout1 10k
${prefix}36 vout1 n7 n14 vss ${nmos} ${width}
${prefix}37 vout1 n21 vdd vdd ${pmos} ${mir}
G38 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n21 n21 vdd vdd ${pmos} ${mir}
G40 n21 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_05916
