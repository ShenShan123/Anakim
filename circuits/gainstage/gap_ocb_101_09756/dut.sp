* Analog Circuits SKY130, ocb_sky130_101_09756. See docs/source-audit.md.
.subckt gap_ocb_101_09756 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n7 vss ${nmos} ${width}
${prefix}3 n5 n11 vdd vdd ${pmos} ${mir}
G4 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
G6 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n8 vss ${nmos} ${width}
${prefix}9 n5 n12 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
G12 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 vout1 n5 n9 vss ${nmos} ${width}
${prefix}15 vout1 n13 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
G18 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n5 vout1 1p
R20 n5 n6 10k
C21 n6 vout1 1p
${prefix}22 vout1 n5 n10 vss ${nmos} ${width}
${prefix}23 vout1 n14 vdd vdd ${pmos} ${mir}
G24 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n14 n14 vdd vdd ${pmos} ${mir}
G26 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n5 vout1 1p
R28 n5 vout1 10k
.ends gap_ocb_101_09756
