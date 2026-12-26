* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_04152 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n16 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n16 n16 vdd vdd ${pmos} ${mir}
G6 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n10 vss ${nmos} ${width}
${prefix}8 n5 n17 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n17 n17 vdd vdd ${pmos} ${mir}
G11 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n11 vss ${nmos} ${width}
${prefix}13 n6 n18 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
G16 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R17 n5 n6 10k
${prefix}18 n7 n5 n12 vss ${nmos} ${width}
${prefix}19 n7 n19 vdd vdd ${pmos} ${mir}
G20 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n19 n19 vdd vdd ${pmos} ${mir}
G22 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n7 n6 n13 vss ${nmos} ${width}
${prefix}24 n7 n20 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n20 n20 vdd vdd ${pmos} ${mir}
G27 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 vout1 n7 n14 vss ${nmos} ${width}
${prefix}29 vout1 n21 vdd vdd ${pmos} ${mir}
G30 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n21 n21 vdd vdd ${pmos} ${mir}
G32 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 vout1 1p
${prefix}34 vout1 n7 n15 vss ${nmos} ${width}
${prefix}35 vout1 n22 vdd vdd ${pmos} ${mir}
G36 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n22 n22 vdd vdd ${pmos} ${mir}
G38 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n7 n8 1p
R40 n8 vout1 10k
.ends sky_ocb_101_04152
