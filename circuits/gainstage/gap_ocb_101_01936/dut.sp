* Analog Circuits SKY130, ocb_sky130_101_01936. See docs/source-audit.md.
.subckt gap_ocb_101_01936 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n7 vss ${nmos} ${width}
${prefix}4 n6 n11 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
G7 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n6 1p
${prefix}9 n6 n4 n8 vss ${nmos} ${width}
${prefix}10 n6 n12 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
G13 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n6 1p
${prefix}15 vout1 n6 n9 vss ${nmos} ${width}
${prefix}16 vout1 n13 vdd vdd ${pmos} ${mir}
G17 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
G19 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n6 n10 vss ${nmos} ${width}
${prefix}21 vout1 n14 vdd vdd ${pmos} ${mir}
G22 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
G24 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n6 vout1 1p
R26 n6 vout1 10k
.ends gap_ocb_101_01936
