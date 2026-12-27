* Analog Circuits SKY130, ocb_sky130_101_08568. See docs/source-audit.md.
.subckt gap_ocb_101_08568 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n7 vss ${nmos} ${width}
${prefix}4 n6 n12 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
G7 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n8 vss ${nmos} ${width}
${prefix}9 n6 n13 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 vout1 n6 n9 vss ${nmos} ${width}
${prefix}14 vout1 n14 vdd vdd ${pmos} ${mir}
G15 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n14 n14 vdd vdd ${pmos} ${mir}
G17 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 vout1 n6 n10 vss ${nmos} ${width}
${prefix}19 vout1 n15 vdd vdd ${pmos} ${mir}
G20 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
G22 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n6 vout1 1p
R24 n6 vout1 10k
${prefix}25 vout1 n6 n11 vss ${nmos} ${width}
${prefix}26 vout1 n16 vdd vdd ${pmos} ${mir}
G27 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
G29 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n6 vout1 1p
R31 n6 vout1 10k
.ends gap_ocb_101_08568
