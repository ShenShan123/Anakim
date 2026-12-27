* Analog Circuits SKY130, ocb_sky130_101_00114. See docs/source-audit.md.
.subckt gap_ocb_101_00114 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n6 vss ${nmos} ${width}
${prefix}4 n5 n10 vdd vdd ${pmos} ${mir}
G5 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
G7 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n5 1p
${prefix}9 n5 n4 n7 vss ${nmos} ${width}
${prefix}10 n5 n11 vdd vdd ${pmos} ${mir}
G11 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
G13 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n5 1p
${prefix}15 vout1 n5 n8 vss ${nmos} ${width}
${prefix}16 vout1 n12 vdd vdd ${pmos} ${mir}
G17 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 vout1 1p
${prefix}21 vout1 n5 n9 vss ${nmos} ${width}
${prefix}22 vout1 n13 vdd vdd ${pmos} ${mir}
G23 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n13 n13 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
R26 n5 vout1 10k
.ends gap_ocb_101_00114
