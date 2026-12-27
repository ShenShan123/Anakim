* Analog Circuits SKY130, ocb_sky130_101_02614. See docs/source-audit.md.
.subckt gap_ocb_101_02614 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n8 vss ${nmos} ${width}
${prefix}3 n5 n12 vdd vdd ${pmos} ${mir}
G4 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n12 n12 vdd vdd ${pmos} ${mir}
G6 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n9 vss ${nmos} ${width}
${prefix}9 n5 n13 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n10 vss ${nmos} ${width}
${prefix}15 n6 n14 vdd vdd ${pmos} ${mir}
G16 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
G18 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n6 n11 vss ${nmos} ${width}
${prefix}20 vout1 n15 vdd vdd ${pmos} ${mir}
G21 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
G23 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n6 vout1 1p
R25 n6 n7 10k
C26 n7 vout1 1p
.ends gap_ocb_101_02614
