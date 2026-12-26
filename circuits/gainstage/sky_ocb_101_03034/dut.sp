* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_03034 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n16 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n16 n16 vdd vdd ${pmos} ${mir}
G6 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n10 vss ${nmos} ${width}
${prefix}9 n5 n17 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n11 vss ${nmos} ${width}
${prefix}15 n6 n18 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n18 n18 vdd vdd ${pmos} ${mir}
G18 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 n7 1p
R20 n7 n6 10k
${prefix}21 vout1 n5 n12 vss ${nmos} ${width}
${prefix}22 vout1 n19 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
R26 n5 vout1 10k
${prefix}27 n8 n5 n13 vss ${nmos} ${width}
${prefix}28 n8 n20 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n20 n20 vdd vdd ${pmos} ${mir}
G31 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n5 n8 1p
${prefix}33 n8 n6 n14 vss ${nmos} ${width}
${prefix}34 n8 n21 vdd vdd ${pmos} ${mir}
G35 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n21 n21 vdd vdd ${pmos} ${mir}
G37 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n6 n8 1p
${prefix}39 vout1 n8 n15 vss ${nmos} ${width}
${prefix}40 vout1 n22 vdd vdd ${pmos} ${mir}
G41 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}42 n22 n22 vdd vdd ${pmos} ${mir}
G43 n22 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_03034
