* Analog Circuits SKY130, ocb_sky130_101_04976. See docs/source-audit.md.
.subckt gap_ocb_101_04976 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 vout1 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 n4 vout1 10k
R8 vin1 n6 10k
C9 n6 n5 1p
${prefix}10 n7 vin1 n9 vss ${nmos} ${width}
${prefix}11 n7 n14 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
G14 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C15 vin1 n7 1p
${prefix}16 n7 n5 n10 vss ${nmos} ${width}
${prefix}17 n7 n15 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
G20 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n7 1p
${prefix}22 vout1 n7 n11 vss ${nmos} ${width}
${prefix}23 vout1 n16 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n7 vout1 1p
${prefix}28 vout1 n7 n12 vss ${nmos} ${width}
${prefix}29 vout1 n17 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
G32 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R33 n7 vout1 10k
.ends gap_ocb_101_04976
