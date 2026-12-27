* Analog Circuits SKY130, ocb_sky130_101_02444. See docs/source-audit.md.
.subckt gap_ocb_101_02444 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n15 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n15 n15 vdd vdd ${pmos} ${mir}
G6 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n10 vss ${nmos} ${width}
${prefix}9 n5 n16 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 vout1 n5 n11 vss ${nmos} ${width}
${prefix}15 vout1 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 n6 1p
R20 n6 vout1 10k
R21 n5 n7 10k
C22 n5 n7 1p
${prefix}23 n8 n5 n12 vss ${nmos} ${width}
${prefix}24 n8 n18 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n18 n18 vdd vdd ${pmos} ${mir}
G27 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 n8 1p
${prefix}29 n8 n7 n13 vss ${nmos} ${width}
${prefix}30 n8 n19 vdd vdd ${pmos} ${mir}
G31 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
G33 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n7 n8 1p
${prefix}35 vout1 n8 n14 vss ${nmos} ${width}
${prefix}36 vout1 n20 vdd vdd ${pmos} ${mir}
G37 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n20 n20 vdd vdd ${pmos} ${mir}
G39 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C40 n8 vout1 1p
.ends gap_ocb_101_02444
