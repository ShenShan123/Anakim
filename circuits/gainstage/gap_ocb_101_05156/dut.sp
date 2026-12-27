* Analog Circuits SKY130, ocb_sky130_101_05156. See docs/source-audit.md.
.subckt gap_ocb_101_05156 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n8 vss ${nmos} ${width}
${prefix}4 n6 n12 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
G7 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n9 vss ${nmos} ${width}
${prefix}9 n6 n13 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 vout1 n6 n10 vss ${nmos} ${width}
${prefix}14 vout1 n14 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n14 n14 vdd vdd ${pmos} ${mir}
G17 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n6 vout1 1p
${prefix}19 vout1 n6 n11 vss ${nmos} ${width}
${prefix}20 vout1 n15 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
G23 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n6 n7 1p
R25 n7 vout1 10k
.ends gap_ocb_101_05156
