* Analog Circuits SKY130, ocb_sky130_101_08710. See docs/source-audit.md.
.subckt gap_ocb_101_08710 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
C7 vin1 vout1 1p
R8 n4 n5 10k
C9 n4 n5 1p
${prefix}10 n6 n4 n8 vss ${nmos} ${width}
${prefix}11 n6 n12 vdd vdd ${pmos} ${mir}
G12 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
G14 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n4 n6 1p
${prefix}16 n6 n5 n9 vss ${nmos} ${width}
${prefix}17 n6 n13 vdd vdd ${pmos} ${mir}
G18 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
G20 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n6 1p
${prefix}22 vout1 n6 n10 vss ${nmos} ${width}
${prefix}23 vout1 n14 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n14 n14 vdd vdd ${pmos} ${mir}
G26 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R27 n6 vout1 10k
C28 n6 vout1 1p
.ends gap_ocb_101_08710
