* Analog Circuits SKY130, ocb_sky130_101_04226. See docs/source-audit.md.
.subckt gap_ocb_101_04226 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n6 vss ${nmos} ${width}
${prefix}3 n5 n11 vdd vdd ${pmos} ${mir}
G4 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
G6 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n7 vss ${nmos} ${width}
${prefix}8 n5 n12 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
G11 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 vout1 n5 n8 vss ${nmos} ${width}
${prefix}13 vout1 n13 vdd vdd ${pmos} ${mir}
G14 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
G16 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n5 vout1 1p
${prefix}18 vout1 n5 n9 vss ${nmos} ${width}
${prefix}19 vout1 n14 vdd vdd ${pmos} ${mir}
G20 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
G22 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R23 n5 vout1 10k
${prefix}24 vout1 n5 n10 vss ${nmos} ${width}
${prefix}25 vout1 n15 vdd vdd ${pmos} ${mir}
G26 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n15 n15 vdd vdd ${pmos} ${mir}
G28 n15 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04226
