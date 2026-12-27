* Analog Circuits SKY130, ocb_sky130_101_08308. See docs/source-audit.md.
.subckt gap_ocb_101_08308 vdd vin1 vout1 vss
R1 vin1 n4 10k
R2 vin1 n5 10k
C3 n5 vout1 1p
${prefix}4 n6 vin1 n8 vss ${nmos} ${width}
${prefix}5 n6 n12 vdd vdd ${pmos} ${mir}
G6 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n12 n12 vdd vdd ${pmos} ${mir}
G8 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n6 n4 n9 vss ${nmos} ${width}
${prefix}10 n6 n13 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n13 n13 vdd vdd ${pmos} ${mir}
G13 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 vout1 n6 n10 vss ${nmos} ${width}
${prefix}15 vout1 n14 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
G18 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n6 n11 vss ${nmos} ${width}
${prefix}20 vout1 n15 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
G23 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n6 n7 1p
R25 n7 vout1 10k
.ends gap_ocb_101_08308
