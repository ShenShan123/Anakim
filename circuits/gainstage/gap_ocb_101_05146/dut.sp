* Analog Circuits SKY130, ocb_sky130_101_05146. See docs/source-audit.md.
.subckt gap_ocb_101_05146 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 vout1 10k
${prefix}8 n5 n4 n7 vss ${nmos} ${width}
${prefix}9 n5 n11 vdd vdd ${pmos} ${mir}
G10 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
C14 n4 vout1 1p
${prefix}15 vout1 n5 n8 vss ${nmos} ${width}
${prefix}16 vout1 n12 vdd vdd ${pmos} ${mir}
G17 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 vout1 n5 n9 vss ${nmos} ${width}
${prefix}21 vout1 n13 vdd vdd ${pmos} ${mir}
G22 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n13 n13 vdd vdd ${pmos} ${mir}
G24 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n5 vout1 1p
R26 n5 vout1 10k
.ends gap_ocb_101_05146
