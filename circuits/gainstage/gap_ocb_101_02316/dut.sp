* Analog Circuits SKY130, ocb_sky130_101_02316. See docs/source-audit.md.
.subckt gap_ocb_101_02316 vdd vin1 vout1 vss
C1 vin1 n4 1p
R2 vin1 n5 10k
C3 vin1 n5 1p
${prefix}4 n6 vin1 n8 vss ${nmos} ${width}
${prefix}5 n6 n14 vdd vdd ${pmos} ${mir}
G6 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
G8 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C9 vin1 n6 1p
${prefix}10 n6 n4 n9 vss ${nmos} ${width}
${prefix}11 n6 n15 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
G14 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n6 1p
${prefix}16 n6 n5 n10 vss ${nmos} ${width}
${prefix}17 n6 n16 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
G20 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n6 1p
${prefix}22 n7 n6 n11 vss ${nmos} ${width}
${prefix}23 n7 n17 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n17 n17 vdd vdd ${pmos} ${mir}
G26 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n7 1p
${prefix}28 vout1 n7 n12 vss ${nmos} ${width}
${prefix}29 vout1 n18 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
G32 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 vout1 1p
${prefix}34 vout1 n7 n13 vss ${nmos} ${width}
${prefix}35 vout1 n19 vdd vdd ${pmos} ${mir}
G36 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n19 n19 vdd vdd ${pmos} ${mir}
G38 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n7 vout1 1p
.ends gap_ocb_101_02316
