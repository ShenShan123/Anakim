* Analog Circuits SKY130, ocb_sky130_101_07492. See docs/source-audit.md.
.subckt gap_ocb_101_07492 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
R3 vin1 n6 10k
${prefix}4 n7 vin1 n9 vss ${nmos} ${width}
${prefix}5 n7 n15 vdd vdd ${pmos} ${mir}
G6 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n15 n15 vdd vdd ${pmos} ${mir}
G8 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C9 vin1 n7 1p
${prefix}10 n8 n4 n10 vss ${nmos} ${width}
${prefix}11 n8 n16 vdd vdd ${pmos} ${mir}
G12 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
G14 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n8 1p
${prefix}16 n7 n6 n11 vss ${nmos} ${width}
${prefix}17 n7 n17 vdd vdd ${pmos} ${mir}
G18 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n17 n17 vdd vdd ${pmos} ${mir}
G20 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n6 n7 1p
${prefix}22 n8 n7 n12 vss ${nmos} ${width}
${prefix}23 n8 n18 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n7 n8 1p
${prefix}28 vout1 n8 n13 vss ${nmos} ${width}
${prefix}29 vout1 n19 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n19 n19 vdd vdd ${pmos} ${mir}
G32 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 vout1 n8 n14 vss ${nmos} ${width}
${prefix}34 vout1 n20 vdd vdd ${pmos} ${mir}
G35 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n20 n20 vdd vdd ${pmos} ${mir}
G37 n20 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_07492
