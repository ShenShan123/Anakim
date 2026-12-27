* Analog Circuits SKY130, ocb_sky130_101_00686. See docs/source-audit.md.
.subckt gap_ocb_101_00686 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n14 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n14 n14 vdd vdd ${pmos} ${mir}
G6 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n9 vss ${nmos} ${width}
${prefix}9 n5 n15 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
G12 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n10 vss ${nmos} ${width}
${prefix}15 n6 n16 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
G18 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 n6 1p
R20 n5 n6 10k
${prefix}21 n7 n5 n11 vss ${nmos} ${width}
${prefix}22 n7 n17 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 n7 1p
${prefix}27 n7 n6 n12 vss ${nmos} ${width}
${prefix}28 n7 n18 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n18 n18 vdd vdd ${pmos} ${mir}
G31 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n6 n7 1p
${prefix}33 vout1 n7 n13 vss ${nmos} ${width}
${prefix}34 vout1 n19 vdd vdd ${pmos} ${mir}
G35 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n19 n19 vdd vdd ${pmos} ${mir}
G37 n19 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_00686
