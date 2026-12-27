* Analog Circuits SKY130, ocb_sky130_101_02834. See docs/source-audit.md.
.subckt gap_ocb_101_02834 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n9 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
G8 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
${prefix}12 vout1 n4 n7 vss ${nmos} ${width}
${prefix}13 vout1 n11 vdd vdd ${pmos} ${mir}
G14 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 vout1 n4 n8 vss ${nmos} ${width}
${prefix}18 vout1 n12 vdd vdd ${pmos} ${mir}
G19 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n12 n12 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n4 vout1 1p
R23 n4 vout1 10k
C24 n4 vout1 1p
.ends gap_ocb_101_02834
