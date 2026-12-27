* Analog Circuits SKY130, ocb_sky130_101_00016. See docs/source-audit.md.
.subckt gap_ocb_101_00016 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n6 vss ${nmos} ${width}
${prefix}4 n5 n10 vdd vdd ${pmos} ${mir}
G5 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
G7 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n5 n4 n7 vss ${nmos} ${width}
${prefix}9 n5 n11 vdd vdd ${pmos} ${mir}
G10 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
G12 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 vout1 n5 n8 vss ${nmos} ${width}
${prefix}14 vout1 n12 vdd vdd ${pmos} ${mir}
G15 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 vout1 1p
${prefix}19 vout1 n5 n9 vss ${nmos} ${width}
${prefix}20 vout1 n13 vdd vdd ${pmos} ${mir}
G21 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n13 n13 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n5 vout1 1p
R25 n5 vout1 10k
.ends gap_ocb_101_00016
