* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_01702 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n4 10k
${prefix}8 n5 vin1 n11 vss ${nmos} ${width}
${prefix}9 n5 n18 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n18 n18 vdd vdd ${pmos} ${mir}
G12 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C13 vin1 n5 1p
${prefix}14 n5 n4 n12 vss ${nmos} ${width}
${prefix}15 n5 n19 vdd vdd ${pmos} ${mir}
G16 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n19 n19 vdd vdd ${pmos} ${mir}
G18 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n5 1p
${prefix}20 vout1 n5 n13 vss ${nmos} ${width}
${prefix}21 vout1 n20 vdd vdd ${pmos} ${mir}
G22 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n20 n20 vdd vdd ${pmos} ${mir}
G24 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 n6 1p
R26 n6 vout1 10k
R27 n5 n8 10k
C28 n8 n7 1p
${prefix}29 n9 n5 n14 vss ${nmos} ${width}
${prefix}30 n9 n21 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n21 n21 vdd vdd ${pmos} ${mir}
G33 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n9 n7 n15 vss ${nmos} ${width}
${prefix}35 n9 n22 vdd vdd ${pmos} ${mir}
G36 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n22 n22 vdd vdd ${pmos} ${mir}
G38 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 vout1 n9 n16 vss ${nmos} ${width}
${prefix}40 vout1 n23 vdd vdd ${pmos} ${mir}
G41 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}42 n23 n23 vdd vdd ${pmos} ${mir}
G43 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C44 n9 vout1 1p
.ends sky_ocb_101_01702
