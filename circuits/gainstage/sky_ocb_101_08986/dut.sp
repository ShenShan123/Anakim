* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_08986 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n15 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n15 n15 vdd vdd ${pmos} ${mir}
G6 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n9 vss ${nmos} ${width}
${prefix}9 n5 n16 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n10 vss ${nmos} ${width}
${prefix}15 n6 n17 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R19 n5 n6 10k
${prefix}20 vout1 n5 n11 vss ${nmos} ${width}
${prefix}21 vout1 n18 vdd vdd ${pmos} ${mir}
G22 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n18 n18 vdd vdd ${pmos} ${mir}
G24 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 vout1 1p
${prefix}26 n7 n5 n12 vss ${nmos} ${width}
${prefix}27 n7 n19 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n19 n19 vdd vdd ${pmos} ${mir}
G30 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n7 n6 n13 vss ${nmos} ${width}
${prefix}32 n7 n20 vdd vdd ${pmos} ${mir}
G33 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 vout1 n7 n14 vss ${nmos} ${width}
${prefix}37 vout1 n21 vdd vdd ${pmos} ${mir}
G38 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n21 n21 vdd vdd ${pmos} ${mir}
G40 n21 vss cur='v(vdd,vss)*vb*10u/vd'
.ends sky_ocb_101_08986
